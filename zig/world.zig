const std = @import("std");
const Allocator = std.mem.Allocator;
// const ArrayList = std.ArrayList;
const StringHashMap = std.StringHashMap;
const Io = std.Io;
const Cell = @import("cell.zig").Cell;

// zig fmt: off
const directions = [_]struct { i32, i32 }{
    .{ -1, 1 },  .{ 0, 1 },  .{ 1, 1 },  // above
    .{ -1, 0 },              .{ 1, 0 },  // sides
    .{ -1, -1 }, .{ 0, -1 }, .{ 1, -1 }, // below
};
// zig fmt: on

const Errors = error{
    LocationOccupied,
};

pub const World = struct {
    allocator: Allocator,
    tick: u32,
    width: u32,
    height: u32,
    cells: StringHashMap(*Cell),

    pub fn init(allocator: Allocator, io: Io, width: u32, height: u32) !*World {
        const world = try allocator.create(World);
        errdefer allocator.destroy(world);
        world.* = .{ .allocator = allocator, .tick = 0, .width = width, .height = height, .cells = .init(allocator) };
        errdefer world.deinit();

        try world.populateCells(io);
        try world.prepopulateNeighbours();

        return world;
    }

    pub fn deinit(self: *World) void {
        var it = self.cells.iterator();
        while (it.next()) |entry| {
            entry.value_ptr.*.deinit(self.allocator);
            self.allocator.free(entry.key_ptr.*);
            self.allocator.destroy(entry.value_ptr.*);
        }
        self.cells.deinit();
    }

    pub fn doTick(self: *World) void {
        // First determine the action for all cells
        var it = self.cells.valueIterator();
        while (it.next()) |val| {
            const cell = val.*;
            const alive_neighbours = cell.aliveNeighbours();
            if (!cell.alive and alive_neighbours == 3) {
                cell.next_state = true;
            } else if (alive_neighbours < 2 or alive_neighbours > 3) {
                cell.next_state = false;
            } else {
                cell.next_state = cell.alive;
            }
        }

        // Then execute the determined action for all cells
        it = self.cells.valueIterator();
        while (it.next()) |val| {
            const cell = val.*;
            cell.alive = cell.next_state orelse false;
        }

        self.tick += 1;
    }

    pub fn render(self: *World) ![]const u8 {
        const render_size = self.width * self.height + self.height;

        // The following is slower
        // var rendering = ArrayList(u8).empty;
        // try rendering.ensureTotalCapacity(self.allocator, render_size);
        // for (0..self.height) |y| {
        //     for (0..self.width) |x| {
        //         if (self.cellAt(@intCast(x), @intCast(y))) |cell| {
        //             try rendering.append(self.allocator, cell.toChar());
        //         }
        //     }
        //     try rendering.append(self.allocator, '\n');
        // }
        // return rendering.toOwnedSlice(self.allocator);

        // The following is the fastest
        const buffer = try self.allocator.alloc(u8, render_size);
        var idx: u32 = 0;
        for (0..self.height) |y| {
            for (0..self.width) |x| {
                if (self.cellAt(@intCast(x), @intCast(y))) |cell| {
                    buffer[idx] = cell.toChar();
                    idx += 1;
                }
            }
            buffer[idx] = '\n';
            idx += 1;
        }
        return self.allocator.realloc(buffer, idx);
    }

    fn makeKey(buf: *[24]u8, x: u32, y: u32) []const u8 {
        // The following is slower
        // const key = std.fmt.allocPrint(std.heap.smp_allocator, "{d}-{d}", .{ x, y }) catch unreachable;
        // defer std.heap.smp_allocator.free(key);
        // @memcpy(buf[0..key.len], key);
        // return buf[0..key.len];

        // The following is the fastest
        return std.fmt.bufPrint(buf, "{d}-{d}", .{ x, y }) catch unreachable;
    }

    fn cellAt(self: *World, x: u32, y: u32) ?*Cell {
        var buf: [24]u8 = undefined;
        const key = makeKey(&buf, x, y);

        return self.cells.get(key);
    }

    fn populateCells(self: *World, io: Io) !void {
        const timestamp = Io.Timestamp.now(io, .awake);
        const seed: u64 = @truncate(@as(u96, @bitCast(timestamp.nanoseconds)));
        var prng = std.Random.DefaultPrng.init(seed);
        const rng = prng.random();

        for (0..self.height) |y| {
            for (0..self.width) |x| {
                const random = rng.float(f64);
                const alive = random <= 0.2;
                _ = try self.addCell(@intCast(x), @intCast(y), alive);
            }
        }
    }

    fn addCell(self: *World, x: u32, y: u32, alive: bool) !bool {
        const existing = self.cellAt(x, y);
        if (existing != null) {
            std.debug.print("LocationOccupied({d}-{d})\n", .{ x, y });
            return Errors.LocationOccupied;
        }

        const cell = try Cell.init(self.allocator, x, y, alive);
        errdefer self.allocator.destroy(cell);

        var buf: [24]u8 = undefined;
        const key = try self.allocator.dupe(u8, makeKey(&buf, x, y));
        errdefer self.allocator.free(key);
        try self.cells.put(key, cell);
        return true;
    }

    fn prepopulateNeighbours(self: *World) !void {
        var it = self.cells.valueIterator();
        while (it.next()) |cell| {
            const x: isize = @intCast(cell.*.x);
            const y: isize = @intCast(cell.*.y);

            for (directions) |direction| {
                const rel_x, const rel_y = direction;
                const nx = x + rel_x;
                const ny = y + rel_y;
                if (nx < 0 or ny < 0) {
                    continue; // Out of bounds
                }

                const ux: u32 = @intCast(nx);
                const uy: u32 = @intCast(ny);
                if (ux >= self.width or uy >= self.height) {
                    continue; // Out of bounds
                }

                if (self.cellAt(ux, uy)) |neighbour| {
                    try cell.*.neighbours.append(self.allocator, neighbour);
                }
            }
        }
    }
};
