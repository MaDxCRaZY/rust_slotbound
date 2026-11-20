import io, sys
p = r"D:\NativePort2\TOOLS\love-android\love\src\main\java\org\love2d\android\GameActivity.java"
s = io.open(p, 'r', encoding='utf-8').read()
old = '''        if (android.os.Build.VERSION.SDK_INT >= 28) {
            getWindow().getAttributes().layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_NEVER;
            shortEdgesMode = false;
        }
    }
'''
new = '''        if (android.os.Build.VERSION.SDK_INT >= 28) {
            getWindow().getAttributes().layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_NEVER;
            shortEdgesMode = false;
        }

        // Slotbound Android port: true edge-to-edge gameplay. Hide the status
        // bar, the three-dot system bar and the gesture navigation bar, and
        // re-hide them whenever the user swipes briefly from an edge.
        setImmersiveMode(true);
        final View slotboundDecor = getWindow().getDecorView();
        final int slotboundFlags = View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                | View.SYSTEM_UI_FLAG_FULLSCREEN
                | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY;
        slotboundDecor.setSystemUiVisibility(slotboundFlags);
        slotboundDecor.setOnSystemUiVisibilityChangeListener(
                new View.OnSystemUiVisibilityChangeListener() {
                    @Override
                    public void onSystemUiVisibilityChange(int visibility) {
                        if ((visibility & View.SYSTEM_UI_FLAG_FULLSCREEN) == 0) {
                            slotboundDecor.setSystemUiVisibility(slotboundFlags);
                        }
                    }
                });
    }
'''
if old not in s:
    print('MISS anchor')
    sys.exit(1)
s = s.replace(old, new, 1)
io.open(p, 'w', encoding='utf-8', newline='\n').write(s)
print('patched GameActivity immersive mode')
