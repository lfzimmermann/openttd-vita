# PS Vita SELF and VPK packaging for OpenTTD (PCH-1000 OLED native 960x544)
include("${VITASDK}/share/vita.cmake")

set(VITA_APP_NAME "OpenTTD")
set(VITA_TITLEID "OTTD00001")
set(VITA_VERSION "16.00")

# Set title/app metadata in param.sfo (PS Vita OLED 960x544, +109 MiB extended memory via ATTRIBUTE2=12)
set(VITA_MKSFOEX_FLAGS "${VITA_MKSFOEX_FLAGS} -d PARENTAL_LEVEL=1 -d ATTRIBUTE2=12")

vita_create_self(eboot.bin openttd)

# Package VPK including LiveArea assets and runtime data (lang, baseset, ai, game, docs).
# We invoke vita-pack-vpk after all build targets (openttd, basesets, languages) complete
# so dynamically generated lang/*.lng and baseset/* directories are bundled inside app0:.
set(VITA_ASSETS_DIR "${CMAKE_CURRENT_LIST_DIR}/sce_sys")
set(VITA_CA_BUNDLE "${CMAKE_CURRENT_LIST_DIR}/certs/cacert.pem")
set(VITA_PARAM_SFO "${CMAKE_BINARY_DIR}/param.sfo")
set(VITA_VPK_OUTPUT "${CMAKE_BINARY_DIR}/openttd.vpk")

add_custom_command(
    OUTPUT "${VITA_PARAM_SFO}"
    COMMAND "${VITA_MKSFOEX}" -d PARENTAL_LEVEL=1 -d ATTRIBUTE2=12 -s "APP_VER=${VITA_VERSION}" -s "TITLE_ID=${VITA_TITLEID}" "${VITA_APP_NAME}" "${VITA_PARAM_SFO}"
    DEPENDS eboot.bin-self
    COMMENT "Generating PS Vita param.sfo (${VITA_TITLEID})"
    VERBATIM
)

add_custom_command(
    OUTPUT "${VITA_VPK_OUTPUT}"
    COMMAND "${VITA_PACK_VPK}"
        -s "${VITA_PARAM_SFO}"
        -b "${CMAKE_BINARY_DIR}/eboot.bin"
        -a "${VITA_ASSETS_DIR}/icon0.png=sce_sys/icon0.png"
        -a "${VITA_ASSETS_DIR}/livearea/contents/bg.png=sce_sys/livearea/contents/bg.png"
        -a "${VITA_ASSETS_DIR}/livearea/contents/startup.png=sce_sys/livearea/contents/startup.png"
        -a "${VITA_ASSETS_DIR}/livearea/contents/template.xml=sce_sys/livearea/contents/template.xml"
        -a "${VITA_CA_BUNDLE}=cacert.pem"
        -a "${CMAKE_BINARY_DIR}/lang=lang"
        -a "${CMAKE_BINARY_DIR}/baseset=baseset"
        -a "${CMAKE_SOURCE_DIR}/bin/ai=ai"
        -a "${CMAKE_SOURCE_DIR}/bin/game=game"
        -a "${CMAKE_SOURCE_DIR}/README.md=README.md"
        -a "${CMAKE_SOURCE_DIR}/COPYING.md=COPYING.md"
        -a "${CMAKE_SOURCE_DIR}/CREDITS.md=CREDITS.md"
        "${VITA_VPK_OUTPUT}"
    DEPENDS
        "${VITA_PARAM_SFO}"
        eboot.bin-self
        openttd
        openttd::languages
        openttd::basesets
        "${VITA_ASSETS_DIR}/icon0.png"
        "${VITA_ASSETS_DIR}/livearea/contents/bg.png"
        "${VITA_ASSETS_DIR}/livearea/contents/startup.png"
        "${VITA_ASSETS_DIR}/livearea/contents/template.xml"
        "${VITA_CA_BUNDLE}"
    COMMENT "Packaging PlayStation Vita VPK: openttd.vpk"
    VERBATIM
)

add_custom_target(openttd-vpk ALL DEPENDS "${VITA_VPK_OUTPUT}")
