# FFmpeg API Bindings for Zig Programming Language

[AYCB FFmpeg repository](https://github.com/allyourcodebase/ffmpeg) creates the
libraries. This repository adds hand-written, type-safe Zig API bindings on top.

Unfortunately, the bindings have the tendency to bitrot, which will remain a
problem until [CABIR](https://github.com/ziglang/zig/issues/20654) is available.

This package depends on the ffmpeg package. If you depend on this package then
no separate ffmpeg dependency is needed.

## Usage

1. Update `build.zig.zon`:

```
zig fetch --save git+https://github.com/andrewrk/zig-ffmpeg-bindings.git#1.0.x
```

2. Update `build.zig`:

```
const ffmpeg_bindings = b.dependency("ffmpeg_bindings", .{
    .target = target,
    .optimize = optimize,
    // All the same options from ffmpeg are forwarded.
});
exe.root_module.addImport("av", ffmpeg_dep.module("av"));
```
