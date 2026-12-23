# Distribution build: compiles the runner and installs it with its D-Bus
# service and KRunner plugin entry. Development uses `just`.
cmake_minimum_required(VERSION 3.24)
file(STRINGS Cargo.toml KRYPTOPASS_VERSION REGEX "^version = " LIMIT_COUNT 1)
string(REGEX REPLACE "^version = \"(.*)\"$" "\\1" KRYPTOPASS_VERSION "${KRYPTOPASS_VERSION}")
project(kryptopass-krunner VERSION ${KRYPTOPASS_VERSION} LANGUAGES CXX)

find_package(ECM 6.0 REQUIRED NO_MODULE)
list(APPEND CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs)
include(KDECMakeSettings)
find_program(CARGO_EXECUTABLE cargo REQUIRED)

set(KRYPTOPASS_APP_ID org.kryptopass.desktop)
set(KRYPTOPASS_DISPLAY_NAME KryptoPass)
set(KRYPTOPASS_LICENSE GPL-3.0-or-later)
set(KRYPTOPASS_DEVELOPER_NAME "KryptoPass contributors")

set(KRYPTOPASS_CARGO_ARGS "--locked" CACHE STRING
    "Extra cargo build arguments; packagers can add --offline or --frozen")
set(KRYPTOPASS_CARGO_TARGET_DIR ${CMAKE_CURRENT_BINARY_DIR}/cargo CACHE PATH
    "Cargo target directory; point it at an existing one to reuse its build")
separate_arguments(KRYPTOPASS_CARGO_ARGS_LIST UNIX_COMMAND "${KRYPTOPASS_CARGO_ARGS}")
set(KRYPTOPASS_KRUNNER_BINARY_PATH ${KRYPTOPASS_CARGO_TARGET_DIR}/release/kryptopass-krunner)

# Cargo tracks its own inputs, so the target always runs and rebuilds incrementally.
add_custom_target(kryptopass-krunner ALL
    COMMAND ${CMAKE_COMMAND} -E env CARGO_TARGET_DIR=${KRYPTOPASS_CARGO_TARGET_DIR}
            ${CARGO_EXECUTABLE} build --release ${KRYPTOPASS_CARGO_ARGS_LIST}
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    BYPRODUCTS ${KRYPTOPASS_KRUNNER_BINARY_PATH}
    USES_TERMINAL
    COMMENT "Building kryptopass-krunner with Cargo")

set(KRYPTOPASS_KRUNNER_LAUNCH_COMMAND ${KDE_INSTALL_FULL_BINDIR}/kryptopass-krunner)
configure_file(packaging/org.kryptopass.krunner.service.in
    ${CMAKE_CURRENT_BINARY_DIR}/org.kryptopass.krunner.service @ONLY)
configure_file(packaging/org.kryptopass.krunner.desktop.in
    ${CMAKE_CURRENT_BINARY_DIR}/org.kryptopass.krunner.desktop @ONLY)
# KryptoPass only trusts the runner installed next to its own binary, so both
# need the same prefix.
install(PROGRAMS ${KRYPTOPASS_KRUNNER_BINARY_PATH} DESTINATION ${KDE_INSTALL_BINDIR})
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/org.kryptopass.krunner.service
    DESTINATION ${KDE_INSTALL_DATADIR}/dbus-1/services)
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/org.kryptopass.krunner.desktop
    DESTINATION ${KDE_INSTALL_DATADIR}/krunner/dbusplugins)
