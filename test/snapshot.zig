const std = @import("std");
const build_options = @import("build_options");

test "snapshot" {
    const expected = @embedFile("snapshot_expected.zig");

    const actual_file = try std.fs.cwd().openFile(build_options.snapshot_actual, .{});
    defer actual_file.close();

    var read_buf: [4096]u8 = undefined;
    var threaded_io = std.Io.Threaded.init_single_threaded;
    const io = threaded_io.io();
    var reader = actual_file.reader(io, &read_buf);
    const actual = try reader.interface.allocRemaining(std.testing.allocator, .limited(4 * 1024 * 1024 * 1024));
    defer std.testing.allocator.free(actual);

    if (!std.mem.eql(u8, expected, actual)) {
        std.debug.print("scanner output does not match snapshot\n", .{});
        std.debug.print("diff -C 3 test/snapshot_expected.zig {s}\n", .{build_options.snapshot_actual});
        return error.TestUnexpectedResult;
    }
}
