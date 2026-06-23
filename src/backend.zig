pub const Backend = union(enum) {
    authentication: Authentication,
};

pub const Authentication = struct {};
