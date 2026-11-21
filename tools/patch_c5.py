import io
p = 'render.rs'
s = io.open(p, encoding='utf-8', newline='').read()
anchor = "        /// Rasterise text captured via `sb_text_capture` during this frame."
addition = """        // ---- C5: LÖVE vector shapes ------------------------------------
        // The game draws real geometry with circle/ellipse/arc/line/polygon
        // (278 call sites: option value rings, arrows, glow discs). These
        // were silent no-ops. Vertices are transformed on the CPU with the
        // active Mat and drawn through the same quad program with
        // uRect=(0,0,1,1) and an identity-to-NDC uM.

        fn draw_vertices(&mut self, verts: &[f32]) {
            if verts.is_empty() { return; }
            unsafe {
                glUseProgram(self.program);
                glActiveTexture(GL_TEXTURE0);
                glBindTexture(GL_TEXTURE_2D, self.white_tex);
                let ndc = Mat {
                    a: 2.0 / self.target_w as f32, b: 0.0,
                    c: 0.0, d: -2.0 / self.target_h as f32,
                    tx: -1.0, ty: 1.0,
                }.gl();
                glUniformMatrix3fv(self.u_mvp, 1, GL_FALSE, ndc.as_ptr());
                glUniform4f(self.u_rect, 0.0, 0.0, 1.0, 1.0);
                let c = self.cur_color;
                glUniform4f(self.u_color, c[0], c[1], c[2], c[3]);
                glUniform2f(self.u_view, self.target_w as f32, self.target_h as f32);
                glUniform4f(self.u_uv_rect, 0.0, 0.0, 1.0, 1.0);
                if self.shape_vbo == 0 {
                    let mut vbo = 0u32;
                    glGenBuffers(1, &mut vbo);
                    self.shape_vbo = vbo;
                }
                glBindBuffer(GL_ARRAY_BUFFER, self.shape_vbo);
                glBufferData(GL_ARRAY_BUFFER,
                    (verts.len() * 4) as isize,
                    verts.as_ptr() as *const c_void,
                    GL_STREAM_DRAW);
                glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 8, std::ptr::null());
                glEnableVertexAttribArray(0);
                glDrawArrays(GL_TRIANGLES, 0, (verts.len() / 2) as i32);
                glBindBuffer(GL_ARRAY_BUFFER, 0);
            }
        }

        fn draw_shape(&mut self, kind: &str, mode: &str, pts: &[f32]) {
            let m = self.transform;
            let xf = |x: f32, y: f32| -> (f32, f32) {
                (m.a * x + m.c * y + m.tx, m.b * x + m.d * y + m.ty)
            };
            let lw = self.line_width.max(0.5);
            let fill = mode != "line";
            let mut verts: Vec<f32> = Vec::new();
            let mut push_tri = |a: (f32, f32), b: (f32, f32), c: (f32, f32), out: &mut Vec<f32>| {
                out.extend_from_slice(&[a.0, a.1, b.0, b.1, c.0, c.1]);
            };
            // One stroked segment as a thin quad (two triangles).
            let mut stroke = |p: (f32, f32), q: (f32, f32), out: &mut Vec<f32>| {
                let (dx, dy) = (q.0 - p.0, q.1 - p.1);
                let len = (dx * dx + dy * dy).sqrt();
                if len < 1e-4 { return; }
                let (nx, ny) = (-dy / len * lw * 0.5, dx / len * lw * 0.5);
                let a = (p.0 + nx, p.1 + ny);
                let b = (q.0 + nx, q.1 + ny);
                let c = (q.0 - nx, q.1 - ny);
                let d = (p.0 - nx, p.1 - ny);
                push_tri(a, b, c, out);
                push_tri(a, c, d, out);
            };
            let ring = |cx: f32, cy: f32, rx: f32, ry: f32, n: usize| -> Vec<(f32, f32)> {
                (0..=n).map(|i| {
                    let t = (i as f32) * (std::f32::consts::TAU) / (n as f32);
                    (cx + rx * t.cos(), cy + ry * t.sin())
                }).collect()
            };
            match kind {
                "circle" => {
                    let x = pts.get(0).copied().unwrap_or(0.0);
                    let y = pts.get(1).copied().unwrap_or(0.0);
                    let r = pts.get(2).copied().unwrap_or(0.0);
                    let seg = pts.get(3).copied().unwrap_or(0.0);
                    let n = if seg >= 3.0 { seg as usize } else {
                        ((r * 1.2566).ceil() as usize).clamp(10, 128)
                    };
                    let rp = ring(x, y, r, r, n);
                    if fill {
                        let c = xf(x, y);
                        for w in rp.windows(2) {
                            push_tri(c, xf(w[0].0, w[0].1), xf(w[1].0, w[1].1), &mut verts);
                        }
                    } else {
                        for w in rp.windows(2) { stroke(xf(w[0].0, w[0].1), xf(w[1].0, w[1].1), &mut verts); }
                    }
                }
                "ellipse" => {
                    let x = pts.get(0).copied().unwrap_or(0.0);
                    let y = pts.get(1).copied().unwrap_or(0.0);
                    let rx = pts.get(2).copied().unwrap_or(0.0);
                    let ry = pts.get(3).copied().unwrap_or(rx);
                    let seg = pts.get(4).copied().unwrap_or(0.0);
                    let n = if seg >= 3.0 { seg as usize } else {
                        ((rx.max(ry) * 1.2566).ceil() as usize).clamp(10, 128)
                    };
                    let rp = ring(x, y, rx, ry, n);
                    if fill {
                        let c = xf(x, y);
                        for w in rp.windows(2) {
                            push_tri(c, xf(w[0].0, w[0].1), xf(w[1].0, w[1].1), &mut verts);
                        }
                    } else {
                        for w in rp.windows(2) { stroke(xf(w[0].0, w[0].1), xf(w[1].0, w[1].1), &mut verts); }
                    }
                }
                "arc" => {
                    let x = pts.get(0).copied().unwrap_or(0.0);
                    let y = pts.get(1).copied().unwrap_or(0.0);
                    let r = pts.get(2).copied().unwrap_or(0.0);
                    let a0 = pts.get(3).copied().unwrap_or(0.0);
                    let a1 = pts.get(4).copied().unwrap_or(a0);
                    let seg = pts.get(5).copied().unwrap_or(0.0);
                    let sweep = (a1 - a0).abs();
                    let n = if seg >= 1.0 { seg.max(1.0) as usize } else {
                        ((sweep * r * 0.2).ceil() as usize).clamp(2, 128)
                    };
                    let arc_pts: Vec<(f32, f32)> = (0..=n).map(|i| {
                        let t = a0 + (a1 - a0) * (i as f32) / (n as f32);
                        (x + r * t.cos(), y + r * t.sin())
                    }).collect();
                    if fill {
                        let c = xf(x, y);
                        for w in arc_pts.windows(2) {
                            push_tri(c, xf(w[0].0, w[0].1), xf(w[1].0, w[1].1), &mut verts);
                        }
                    } else {
                        for w in arc_pts.windows(2) { stroke(xf(w[0].0, w[0].1), xf(w[1].0, w[1].1), &mut verts); }
                    }
                }
                "polygon" => {
                    let v: Vec<(f32, f32)> = pts.chunks(2)
                        .filter(|c| c.len() == 2)
                        .map(|c| xf(c[0], c[1]))
                        .collect();
                    if v.len() >= 3 {
                        if fill {
                            // fan triangulation (game UI polygons are convex)
                            for i in 1..v.len() - 1 { push_tri(v[0], v[i], v[i + 1], &mut verts); }
                        } else {
                            for i in 0..v.len() {
                                stroke(v[i], v[(i + 1) % v.len()], &mut verts);
                            }
                        }
                    }
                }
                "line" => {
                    let v: Vec<(f32, f32)> = pts.chunks(2)
                        .filter(|c| c.len() == 2)
                        .map(|c| xf(c[0], c[1]))
                        .collect();
                    for w in v.windows(2) { stroke(w[0], w[1], &mut verts); }
                }
                _ => {}
            }
            self.draw_vertices(&verts);
        }

        /// Rasterise text captured via `sb_text_capture` during this frame."""
assert s.count(anchor) == 1
s = s.replace(anchor, addition)
io.open(p, 'w', encoding='utf-8', newline='').write(s)
print('draw_shape added')
