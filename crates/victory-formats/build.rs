//! Resolve the decoder tables locally. No downloads and no generated
//! assets in the source tree. See docs/asset-policy.md.
use std::{env, fs, path::PathBuf, process::Command};

const TABLE_BYTES: usize = 77_982;
// Original format table in the repository before the source-only migration.
const TABLE_BLOB: &str = "1e548501764588b06e2ed47aa7fed263cd797f3b";

fn main() {
    println!("cargo:rerun-if-changed=build.rs");
    println!("cargo:rerun-if-env-changed=VICTORY_BCPACK_TABLES");
    let table = match env::var_os("VICTORY_BCPACK_TABLES") {
        Some(path) => {
            let path = PathBuf::from(path);
            assert!(
                path.is_absolute(),
                "VICTORY_BCPACK_TABLES must be an absolute path"
            );
            println!("cargo:rerun-if-changed={}", path.display());
            fs::read(path).expect("cannot read VICTORY_BCPACK_TABLES")
        }
        None => {
            // Full clones already have this exact table. Do not fetch a
            // missing object in a partial clone or invoke a content filter.
            Command::new("git")
                .args(["--no-replace-objects", "cat-file", "blob", TABLE_BLOB])
                .env("GIT_NO_LAZY_FETCH", "1")
                .output()
                .ok()
                .filter(|result| result.status.success())
                .map(|result| result.stdout)
                .expect("set VICTORY_BCPACK_TABLES to an external BCPack table file (see docs/asset-policy.md)")
        }
    };
    assert_eq!(table.len(), TABLE_BYTES, "wrong BCPack table size");
    let out = PathBuf::from(env::var_os("OUT_DIR").expect("Cargo OUT_DIR"));
    fs::write(out.join("bcpack-tables.bin"), table)
        .expect("cannot stage decoder tables in Cargo output");
}
