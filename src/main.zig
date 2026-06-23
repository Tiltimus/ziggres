const std = @import("std");
const frontend = @import("./frontend.zig");
const ziggres = @import("ziggres");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const address = try std.Io.net.IpAddress.parseIp4("127.0.0.1", 5433);
    const options = std.Io.net.IpAddress.ConnectOptions{
        .mode = .stream,
        .protocol = .tcp,
    };

    var stream = try address.connect(io, options);

    std.log.debug("{any}", .{stream});

    var db_options = [_]frontend.KeyValue{
        frontend.KeyValue{
            .key = "user",
            .value = "sa",
        },
        frontend.KeyValue{
            .key = "database",
            .value = "ziggres",
        },
    };

    var buffer: [1024]u8 = undefined;
    const writer = stream.writer(io, &buffer);
    var io_writer = writer.interface;

    const startup = frontend.Frontend.StartupMessage.init(&db_options);

    try startup.write(&io_writer);
}
