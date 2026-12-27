const builtin = @import("builtin");

// links
pub const manifest = "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json";
pub const objects = "https://resources.download.minecraft.net/";
pub const profile = "https://api.minecraftservices.com/minecraft/profile";
// game configuration
pub const username = "Player";
pub const memory = 4096;
// paths
pub const root = "minecraft";
pub const versions = root ++ "/versions";
pub const libraries = root ++ "/libraries";
pub const assets = root ++ "/assets";
// system configuration
pub const os = @tagName(builtin.os.tag);
pub const arch = @tagName(builtin.cpu.arch);
pub const prefix = if (builtin.os.tag == .netbsd) "/usr/pkg" else "/usr/local";
pub const lwjgl = struct {
    pub const jars = switch (builtin.os.tag) {
        .openbsd => prefix ++ "/share/lwjgl3/*",
        else => prefix ++ "/share/java/classes/lwjgl3/*",
    };
    pub const natives = prefix ++ "/lib/lwjgl3";
};

pub const java = switch (builtin.os.tag) {
    .freebsd => prefix ++ "/openjdk25/bin/java",
    .openbsd => prefix ++ "/jdk-25/bin/java",
    .netbsd => prefix ++ "/java/openjdk25/bin/java",
    else => "java",
};
