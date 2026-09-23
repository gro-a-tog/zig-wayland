const std = @import("std");
const wayland = @import("wayland");

// Reference each generated interface and its declarations. The examples,
// built alongside, exercise the API in use.
test {
    refInterfaces(wayland.client.wl);
    refInterfaces(wayland.server.wl);
}

fn refInterfaces(comptime namespace: type) void {
    std.testing.refAllDecls(namespace);
    inline for (@typeInfo(namespace).@"struct".decl_names) |name| {
        const decl = @field(namespace, name);
        if (@TypeOf(decl) == type) switch (@typeInfo(decl)) {
            .@"struct", .@"opaque", .@"enum", .@"union" => std.testing.refAllDecls(decl),
            else => {},
        };
    }
}
