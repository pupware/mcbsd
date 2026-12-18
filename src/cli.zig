const std = @import("std");

pub fn help(out: *std.Io.Writer) !void {
    try out.writeAll("mcbsd - a lightweight Minecraft launcher for BSD systems\n" ++
        "\n" ++
        "Usage: mcbsd <command> [options]\n" ++
        "\n" ++
        "Commands:\n" ++
        "\tfetch\t\tList available Minecraft versions\n" ++
        "\tinstall\t\tDownload Minecraft and its resources\n" ++
        "\tlaunch\t\tRun Minecraft\n" ++
        "\thelp\t\tShow this help message\n" ++
        "\n" ++
        "Examples:\n" ++
        "\tmcbsd fetch\n" ++
        "\tmcbsd install 1.21.11\n");
    try out.flush();
}
