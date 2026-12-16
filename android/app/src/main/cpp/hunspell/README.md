# Hunspell 1.7.2 (unverändert)

Quelle: https://github.com/hunspell/hunspell/releases/download/v1.7.2/hunspell-1.7.2.tar.gz
(SHA-256 `11ddfa39afe28c28539fe65fc4f1592d410c1e9b6dd7d8a91ca25d85e9ec65b8`, geladen am 2026-12-16).

Übernommen sind nur die Dateien aus `src/hunspell/` (ohne `Makefile.*` und `hunvisapi.h.in`)
und die Lizenzdateien. Hunspell steht wahlweise unter MPL 1.1, GPL 2.0 oder LGPL 2.1
(`license.hunspell`, `COPYING*`); der Notizblock nutzt es als eigene Bibliothek
`libhunspell.so` unter der MPL 1.1.

Gebaut wird es von Gradle über `../CMakeLists.txt` (siehe `android/app/build.gradle.kts`,
`externalNativeBuild`).
