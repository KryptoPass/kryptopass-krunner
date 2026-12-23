set shell := ["bash", "-uc"]

default:
    @just --list

check:
    cargo check --all-targets

build:
    cargo build

# Formato y clippy.
lint:
    cargo fmt --check
    cargo clippy --all-targets -- -D warnings

test:
    cargo test

# Compila en release e instala con CMake en el mismo prefijo que KryptoPass (por defecto ~/.local).
install prefix=(home_directory() / ".local"):
    cmake -S . -B target/cmake -DCMAKE_INSTALL_PREFIX={{ quote(prefix) }} -DKRYPTOPASS_CARGO_TARGET_DIR={{ quote(justfile_directory() / "target") }}
    cmake --build target/cmake
    cmake --install target/cmake

# Quita exactamente lo que instaló el último `just install`.
uninstall:
    cmake --build target/cmake --target uninstall
