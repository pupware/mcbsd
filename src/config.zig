pub const manifest = "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json";
pub const objects = "https://resources.download.minecraft.net/";
pub const profile = "https://api.minecraftservices.com/minecraft/profile";
pub const root = "minecraft";
pub const client = root ++ "/client.jar";
pub const libraries = root ++ "/libraries";
pub const assets = root ++ "/assets";
pub const arch = "x86_64";

pub const lwjgl = struct {
    pub const jars = "/usr/local/share/java/classes/lwjgl3/*";
    pub const natives = "/usr/local/lib/lwjgl3";
};

pub const java = "/usr/local/openjdk21/bin/java";
