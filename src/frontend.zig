const std = @import("std");
const ArrayList = std.ArrayList;

pub const KeyValue = struct {
    key: []const u8,
    value: []const u8,
};

pub const Frontend = union(enum) {
    startup_message: StartupMessage,
};

pub const StartupMessage = struct {
    options: []KeyValue,

    const TAG: i32 = 196608;

    pub fn init(options: []KeyValue) StartupMessage {
        return StartupMessage{ .options = options };
    }

    pub fn write(self: StartupMessage, writer: *std.Io.Writer) !void {
        var length: i32 = 9;

        for (self.options) |keyvalue| {
            length += @intCast(keyvalue.key.len + keyvalue.value.len + 2);
        }

        try writer.writeInt(i32, @intCast(length), .big);
        try writer.writeInt(i32, TAG, .big);

        for (self.options) |keyvalue| {
            if (keyvalue.key.len != 0) {
                _ = try writer.write(keyvalue.key);
            }
            try writer.writeByte(0);

            if (keyvalue.value.len != 0) {
                _ = try writer.write(keyvalue.value);
            }
            try writer.writeByte(0);
        }

        try writer.writeByte(0);
    }
};

// pub const SASLInitialResponse = struct {
//     mechanism: Mechanism,
//     gs2_header: GS2Header,
//     username: [] const u8,
//     nonce: [] const u8,
// };
