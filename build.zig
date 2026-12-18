const std = @import("std");
const ffmpeg = @import("ffmpeg");

pub const Tls = ffmpeg.Tls;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const avfilter = b.option(bool, "avfilter", "link against libavfilter") orelse true;
    const swresample = b.option(bool, "swresample", "link against libswresample") orelse false;
    const swscale = b.option(bool, "swscale", "link against libswscale") orelse false;

    const ffmpeg_dep = b.dependency("ffmpeg", .{
        .target = target,
        .optimize = optimize,

        .network = b.option(bool, "network", "Enable networking"),
        .tls = b.option(Tls, "tls", "Enable tls support using the specified library"),
        .libmp3lame = b.option(bool, "libmp3lame", "enable MP3 encoding via libmp3lame"),
        .libvorbis = b.option(bool, "libvorbis", "enable Vorbis en/decoding via libvorbis"),
        .libx264 = b.option(bool, "libx264", "enable H.264 encoding via x264"),
    });

    const mod = b.addModule("av", .{
        .root_source_file = b.path("av.zig"),
        .target = target,
        .optimize = optimize,
    });
    mod.linkLibrary(ffmpeg_dep.compilation(.{ .name = "avcodec", .kind = .lib }));
    mod.linkLibrary(ffmpeg_dep.compilation(.{ .name = "avformat", .kind = .lib }));
    if (avfilter) mod.linkLibrary(ffmpeg_dep.compilation(.{ .name = "avfilter", .kind = .lib }));
    if (swresample) mod.linkLibrary(ffmpeg_dep.compilation(.{ .name = "swresample", .kind = .lib }));
    if (swscale) mod.linkLibrary(ffmpeg_dep.compilation(.{ .name = "swscale", .kind = .lib }));
    mod.linkLibrary(ffmpeg_dep.compilation(.{ .name = "avutil", .kind = .lib }));

    const show_metadata = b.addExecutable(.{
        .name = "show_metadata",
        .root_module = b.createModule(.{
            .root_source_file = b.path("examples/show_metadata.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "av", .module = mod },
            },
        }),
    });
    b.installArtifact(show_metadata);
}
