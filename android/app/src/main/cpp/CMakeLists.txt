# Rechtschreibprüfung am Handy (seit 1.40.1): Hunspell als libhunspell.so,
# dieselbe Prüfung wie unter Linux. Dart ruft sie per dart:ffi auf
# (lib/services/hunspell.dart); die Wörterbücher liegen in
# src/main/assets/hunspell. Quelle: hunspell/README.md.
cmake_minimum_required(VERSION 3.22.1)
project(hunspell CXX)

file(GLOB HUNSPELL_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/hunspell/*.cxx)
add_library(hunspell SHARED ${HUNSPELL_SOURCES})

set_target_properties(hunspell PROPERTIES
    CXX_STANDARD 11
    CXX_STANDARD_REQUIRED ON
    CXX_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN ON)

# Nur die C-Schnittstelle (Hunspell_create, Hunspell_spell, …) wird sichtbar.
target_compile_definitions(hunspell PRIVATE BUILDING_LIBHUNSPELL)
target_compile_options(hunspell PRIVATE -O2 -w)
target_link_options(hunspell PRIVATE -Wl,--gc-sections -Wl,-z,max-page-size=16384)
