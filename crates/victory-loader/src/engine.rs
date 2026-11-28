//! Verified RAGE 9 engine-level graphics quality controls for
//! `game_scarlett_master.exe` (build `1.0.2.1`, Xbox Series X|S).
//! Ported from ToLIManl/VIctory-Hydra (Wave 7-9, originally from HSgod/ps5-fpsunlocker-gta6).

use crate::frame_rate::Patched;
use crate::resolution::Site;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ShadowPreset {
    Low1280,
    UltraLow1024,
    Med1536,
    High2048,
}

impl ShadowPreset {
    pub fn parse(spec: &str) -> Option<Self> {
        match spec.trim().to_ascii_lowercase().as_str() {
            "" | "0" | "off" | "stock" => None,
            "1" | "low" | "1280" => Some(Self::Low1280),
            "2" | "ultra" | "ultralow" | "1024" => Some(Self::UltraLow1024),
            "med" | "medium" | "1536" => Some(Self::Med1536),
            "high" | "2048" => Some(Self::High2048),
            _ => None,
        }
    }

    pub fn label(self) -> &'static str {
        match self {
            Self::Low1280 => "1280px (tier 1)",
            Self::UltraLow1024 => "1024px (ultra-low)",
            Self::Med1536 => "1536px (tier 0)",
            Self::High2048 => "2048px (tier 2)",
        }
    }
}

pub fn asked_low_shadows() -> Option<ShadowPreset> {
    let spec = std::env::var("VICTORY_LOW_SHADOWS").ok()?;
    let trimmed = spec.trim();
    if trimmed.is_empty() || trimmed == "0" || trimmed.eq_ignore_ascii_case("off") || trimmed.eq_ignore_ascii_case("stock") {
        return None;
    }
    ShadowPreset::parse(trimmed)
}

pub fn asked_low_volumetric() -> bool {
    std::env::var("VICTORY_LOW_VOLUMETRIC")
        .ok()
        .is_some_and(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "on" | "low" | "128"))
}

pub const SHADOW_RES: Site = Site {
    at: 0x1ce8bb0,
    what: "shadow map resolution tier lookup",
    bytes: &[
        0x56, 0x57, 0x53, 0x48, 0x83, 0xec, 0x20,
        0xbe, 0x00, 0x04, 0x00, 0x00,
        0x83, 0xfa, 0x03,
        0x77, 0x0d,
        0x89, 0xd0,
        0x4c, 0x8d, 0x15, 0x2e, 0x64, 0x6f, 0x04,
        0x41, 0x8b, 0x34, 0x82,
        0x48, 0x8b, 0x7c, 0x24, 0x60,
    ],
};

pub const VOLUMETRIC_RES: Site = Site {
    at: 0x1c9bea0,
    what: "volumetric/reflection map resolution setter",
    bytes: &[
        0x31, 0xc0,
        0x85, 0xc9,
        0xb9, 0x80, 0x00, 0x00, 0x00,
        0xc6, 0x05, 0xc4, 0x8b, 0x8b, 0x06, 0x01,
        0x0f, 0x9f, 0xc0,
        0xc4, 0xe2, 0x79, 0xf7, 0xc9,
        0x89, 0x05, 0x82, 0x57, 0x8b, 0x06,
        0x83, 0xc0, 0x07,
        0x89, 0x0d, 0x61, 0x57, 0x8b, 0x06,
        0x89, 0x05, 0x5f, 0x57, 0x8b, 0x06,
        0xc3,
    ],
};

pub fn shadow_res_code(preset: ShadowPreset) -> Vec<u8> {
    let mut code = SHADOW_RES.bytes.to_vec();
    match preset {
        ShadowPreset::Med1536 => code[12..19].copy_from_slice(&[0xba, 0x00, 0x00, 0x00, 0x00, 0x89, 0xd0]),
        ShadowPreset::Low1280 => code[12..19].copy_from_slice(&[0xba, 0x01, 0x00, 0x00, 0x00, 0x89, 0xd0]),
        ShadowPreset::High2048 => code[12..19].copy_from_slice(&[0xba, 0x02, 0x00, 0x00, 0x00, 0x89, 0xd0]),
        ShadowPreset::UltraLow1024 => code[12..19].copy_from_slice(&[0xba, 0x01, 0x00, 0x00, 0x00, 0xeb, 0x0b]),
    }
    code
}

pub fn low_volumetric_code() -> Vec<u8> {
    let mut code = VOLUMETRIC_RES.bytes.to_vec();
    code[16..19].copy_from_slice(&[0x90, 0x90, 0x90]);
    code
}

/// # Safety
/// The image of `size` bytes at `base` stays mapped and no thread runs its code yet.
#[cfg(windows)]
pub unsafe fn apply_asked(base: usize, size: usize) {
    if let Some(preset) = asked_low_shadows() {
        let code = shadow_res_code(preset);
        let done = unsafe { crate::resolution::write(base, size, &SHADOW_RES, &code) };
        let offset = format!("{:#x}", SHADOW_RES.at);
        match done {
            Patched::Done => tracing::warn!(site = %offset, preset = preset.label(), "engine: low shadows patched"),
            Patched::Differs => tracing::warn!(site = %offset, "engine: low shadows not patched (bytes differ)"),
            Patched::Failed(why) => tracing::warn!(site = %offset, why, "engine: low shadows not patched"),
        }
        println!("engine: {} ({}) at title+{offset}: {done:?}", SHADOW_RES.what, preset.label());
    }
    if asked_low_volumetric() {
        let code = low_volumetric_code();
        let done = unsafe { crate::resolution::write(base, size, &VOLUMETRIC_RES, &code) };
        let offset = format!("{:#x}", VOLUMETRIC_RES.at);
        match done {
            Patched::Done => tracing::warn!(site = %offset, "engine: low volumetric patched (128px / 7 mips)"),
            Patched::Differs => tracing::warn!(site = %offset, "engine: low volumetric not patched (bytes differ)"),
            Patched::Failed(why) => tracing::warn!(site = %offset, why, "engine: low volumetric not patched"),
        }
        println!("engine: {} (128px / 7 mips) at title+{offset}: {done:?}", VOLUMETRIC_RES.what);
    }
}
