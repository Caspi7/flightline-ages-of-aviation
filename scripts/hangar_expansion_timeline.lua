-- Companion timeline dataset for Caspi7 Hangar Expansion (Part 1: Classics & Part 2: Modern & Next-Gen).
-- Auto-detected when hangar-expansion-classics and/or hangar-expansion-modern are active; ignored when not installed.
-- Lua 5.1 / Flightline sandbox compatible (pure data module).

return {
  PACKS = {
    classics = { id = "hangar-expansion-classics", label = "Hangar Expansion: Classics" },
    modern = { id = "hangar-expansion-modern", label = "Hangar Expansion: Modern & Next-Gen" },
  },
  AIRCRAFT = {
    -- Hangar Expansion - Part 1: Classics (64 aircraft)
    ["ef1_ju52_3m"] = { intro = 1932, retire = 1945, pack = "classics" }, -- Junkers Ju 52/3m
    ["ef1_ju90"] = { intro = 1938, retire = 1940, pack = "classics" }, -- Junkers Ju 90
    ["ef1_dc2"] = { intro = 1934, retire = 1937, pack = "classics" }, -- Douglas DC-2
    ["ef1_dc5"] = { intro = 1940, retire = 1942, pack = "classics" }, -- Douglas DC-5
    ["ef1_dc6"] = { intro = 1947, retire = 1951, pack = "classics" }, -- Douglas DC-6
    ["ef1_dc7"] = { intro = 1953, retire = 1955, pack = "classics" }, -- Douglas DC-7
    ["ef1_dc7b"] = { intro = 1955, retire = 1957, pack = "classics" }, -- Douglas DC-7B
    ["ef1_dh89a_rapide"] = { intro = 1934, retire = 1946, pack = "classics" }, -- de Havilland DH.89A Dragon Rapide
    ["ef1_dh104_dove8"] = { intro = 1959, retire = 1967, pack = "classics" }, -- de Havilland DH.104 Dove 8
    ["ef1_dh114_heron2"] = { intro = 1953, retire = 1963, pack = "classics" }, -- de Havilland DH.114 Heron 2
    ["ef1_b314_clipper"] = { intro = 1939, retire = 1941, pack = "classics" }, -- Boeing 314 Clipper
    ["ef1_c46_commando"] = { intro = 1942, retire = 1946, pack = "classics" }, -- Curtiss C-46 Commando
    ["ef1_avro_york"] = { intro = 1944, retire = 1949, pack = "classics" }, -- Avro York
    ["ef1_avro_tudor4"] = { intro = 1947, retire = 1949, pack = "classics" }, -- Avro Tudor IV
    ["ef1_l049_constellation"] = { intro = 1946, retire = 1947, pack = "classics" }, -- Lockheed L-049 Constellation
    ["ef1_l749_constellation"] = { intro = 1947, retire = 1951, pack = "classics" }, -- Lockheed L-749 Constellation
    ["ef1_l1649a_starliner"] = { intro = 1957, retire = 1958, pack = "classics" }, -- Lockheed L-1649A Starliner
    ["ef1_bristol_170_wayfarer"] = { intro = 1946, retire = 1958, pack = "classics" }, -- Bristol 170 Wayfarer
    ["ef1_vickers_viking_1b"] = { intro = 1946, retire = 1950, pack = "classics" }, -- Vickers Viking 1B
    ["ef1_an2"] = { intro = 1948, retire = 2001, pack = "classics" }, -- Antonov An-2
    ["ef1_canadair_c4_argonaut"] = { intro = 1949, retire = 1951, pack = "classics" }, -- Canadair C-4 Argonaut
    ["ef1_il12"] = { intro = 1947, retire = 1949, pack = "classics" }, -- Ilyushin Il-12
    ["ef1_martin_202"] = { intro = 1947, retire = 1948, pack = "classics" }, -- Martin 2-0-2
    ["ef1_cv340"] = { intro = 1952, retire = 1955, pack = "classics" }, -- Convair CV-340
    ["ef1_cv440"] = { intro = 1956, retire = 1958, pack = "classics" }, -- Convair CV-440
    ["ef1_cv600"] = { intro = 1965, retire = 1969, pack = "classics" }, -- Convair CV-600
    ["ef1_cv640"] = { intro = 1965, retire = 1970, pack = "classics" }, -- Convair CV-640
    ["ef1_dhc3_otter"] = { intro = 1952, retire = 1967, pack = "classics" }, -- de Havilland Canada DHC-3 Otter
    ["ef1_viscount_700"] = { intro = 1953, retire = 1958, pack = "classics" }, -- Vickers Viscount 700
    ["ef1_il14m"] = { intro = 1956, retire = 1960, pack = "classics" }, -- Ilyushin Il-14M
    ["ef1_britannia_102"] = { intro = 1957, retire = 1958, pack = "classics" }, -- Bristol Britannia 102
    ["ef1_f27_200"] = { intro = 1958, retire = 1972, pack = "classics" }, -- Fokker F27-200
    ["ef1_f27_500"] = { intro = 1968, retire = 1986, pack = "classics" }, -- Fokker F27-500
    ["ef1_cl44_d4"] = { intro = 1961, retire = 1966, pack = "classics" }, -- Canadair CL-44D4
    ["ef1_an24b"] = { intro = 1963, retire = 1979, pack = "classics" }, -- Antonov An-24B
    ["ef1_avro_748_1"] = { intro = 1962, retire = 1965, pack = "classics" }, -- Avro 748-1
    ["ef1_hs748_2a"] = { intro = 1967, retire = 1979, pack = "classics" }, -- Hawker Siddeley HS 748-2A
    ["ef1_hs748_2b"] = { intro = 1979, retire = 1988, pack = "classics" }, -- Hawker Siddeley HS 748-2B
    ["ef1_nord_262a"] = { intro = 1964, retire = 1974, pack = "classics" }, -- Nord 262A
    ["ef1_ys11_100"] = { intro = 1965, retire = 1968, pack = "classics" }, -- NAMC YS-11-100
    ["ef1_ys11a_200"] = { intro = 1968, retire = 1973, pack = "classics" }, -- NAMC YS-11A-200
    ["ef1_ys11a_500"] = { intro = 1970, retire = 1974, pack = "classics" }, -- NAMC YS-11A-500
    ["ef1_dh106_comet1a"] = { intro = 1952, retire = 1954, pack = "classics" }, -- de Havilland Comet 1A
    ["ef1_dh106_comet4"] = { intro = 1958, retire = 1962, pack = "classics" }, -- de Havilland Comet 4
    ["ef1_dh106_comet4b"] = { intro = 1960, retire = 1963, pack = "classics" }, -- de Havilland Comet 4B
    ["ef1_dh106_comet4c"] = { intro = 1960, retire = 1964, pack = "classics" }, -- de Havilland Comet 4C
    ["ef1_tu104a"] = { intro = 1957, retire = 1960, pack = "classics" }, -- Tupolev Tu-104A
    ["ef1_b707_220"] = { intro = 1959, retire = 1960, pack = "classics" }, -- Boeing 707-220
    ["ef1_b707_320"] = { intro = 1959, retire = 1963, pack = "classics" }, -- Boeing 707-320
    ["ef1_b707_420"] = { intro = 1960, retire = 1963, pack = "classics" }, -- Boeing 707-420
    ["ef1_b707_320c"] = { intro = 1963, retire = 1978, pack = "classics" }, -- Boeing 707-320C
    ["ef1_b720"] = { intro = 1960, retire = 1962, pack = "classics" }, -- Boeing 720
    ["ef1_b727_200"] = { intro = 1967, retire = 1972, pack = "classics" }, -- Boeing 727-200
    ["ef1_b737_200"] = { intro = 1968, retire = 1971, pack = "classics" }, -- Boeing 737-200
    ["ef1_dc8_20"] = { intro = 1960, retire = 1961, pack = "classics" }, -- Douglas DC-8-20
    ["ef1_dc8_30"] = { intro = 1960, retire = 1963, pack = "classics" }, -- Douglas DC-8-30
    ["ef1_dc8_40"] = { intro = 1960, retire = 1963, pack = "classics" }, -- Douglas DC-8-40
    ["ef1_dc8_61"] = { intro = 1967, retire = 1971, pack = "classics" }, -- Douglas DC-8-61
    ["ef1_dc9_20"] = { intro = 1969, retire = 1972, pack = "classics" }, -- Douglas DC-9-20
    ["ef1_caravelle_6r"] = { intro = 1961, retire = 1967, pack = "classics" }, -- Sud Aviation Caravelle VI-R
    ["ef1_caravelle_10b3"] = { intro = 1965, retire = 1972, pack = "classics" }, -- Sud Aviation Caravelle 10B3
    ["ef1_trident_1c"] = { intro = 1964, retire = 1966, pack = "classics" }, -- Hawker Siddeley Trident 1C
    ["ef1_trident_2e"] = { intro = 1968, retire = 1978, pack = "classics" }, -- Hawker Siddeley Trident 2E
    ["ef1_super_vc10"] = { intro = 1965, retire = 1970, pack = "classics" }, -- Vickers Super VC10

    -- Hangar Expansion - Part 2: Modern & Next-Gen (64 aircraft)
    ["ef2_bac_111_200"] = { intro = 1965, retire = 1971, pack = "modern" }, -- BAC One-Eleven 200
    ["ef2_bac_111_400"] = { intro = 1966, retire = 1972, pack = "modern" }, -- BAC One-Eleven 400
    ["ef2_bac_111_475"] = { intro = 1971, retire = 1977, pack = "modern" }, -- BAC One-Eleven 475
    ["ef2_il62"] = { intro = 1967, retire = 1978, pack = "modern" }, -- Ilyushin Il-62
    ["ef2_f28_2000"] = { intro = 1972, retire = 1976, pack = "modern" }, -- Fokker F28-2000
    ["ef2_f28_3000"] = { intro = 1977, retire = 1986, pack = "modern" }, -- Fokker F28-3000
    ["ef2_b747_100sr"] = { intro = 1973, retire = 1975, pack = "modern" }, -- Boeing 747-100SR
    ["ef2_b747_100b"] = { intro = 1979, retire = 1986, pack = "modern" }, -- Boeing 747-100B
    ["ef2_b747_200m"] = { intro = 1975, retire = 1991, pack = "modern" }, -- Boeing 747-200M Combi
    ["ef2_b747_400m"] = { intro = 1989, retire = 2002, pack = "modern" }, -- Boeing 747-400M Combi
    ["ef2_b767_200"] = { intro = 1982, retire = 1994, pack = "modern" }, -- Boeing 767-200
    ["ef2_a300b1"] = { intro = 1974, retire = 1975, pack = "modern" }, -- Airbus A300B1
    ["ef2_a300_600"] = { intro = 1984, retire = 1993, pack = "modern" }, -- Airbus A300-600
    ["ef2_l1011_100"] = { intro = 1975, retire = 1984, pack = "modern" }, -- Lockheed L-1011-100
    ["ef2_l1011_200"] = { intro = 1977, retire = 1984, pack = "modern" }, -- Lockheed L-1011-200
    ["ef2_vfw_614"] = { intro = 1975, retire = 1977, pack = "modern" }, -- VFW-Fokker 614
    ["ef2_tu154b2"] = { intro = 1978, retire = 1986, pack = "modern" }, -- Tupolev Tu-154B-2
    ["ef2_md88"] = { intro = 1988, retire = 1997, pack = "modern" }, -- McDonnell Douglas MD-88
    ["ef2_dhc6_100"] = { intro = 1966, retire = 1968, pack = "modern" }, -- DHC-6-100
    ["ef2_dhc6_200"] = { intro = 1968, retire = 1969, pack = "modern" }, -- DHC-6-200
    ["ef2_dash8_q200"] = { intro = 1995, retire = 2009, pack = "modern" }, -- Dash 8-Q200
    ["ef2_dash8_q300"] = { intro = 1996, retire = 2009, pack = "modern" }, -- Dash 8-Q300
    ["ef2_beech_99"] = { intro = 1968, retire = 1986, pack = "modern" }, -- Beechcraft 99
    ["ef2_beech_1900c"] = { intro = 1984, retire = 1991, pack = "modern" }, -- Beechcraft 1900C
    ["ef2_bn_trislander"] = { intro = 1971, retire = 1984, pack = "modern" }, -- Britten-Norman Trislander
    ["ef2_emb_110p1"] = { intro = 1973, retire = 1990, pack = "modern" }, -- Embraer EMB-110P1
    ["ef2_emb_110p2"] = { intro = 1978, retire = 1990, pack = "modern" }, -- Embraer EMB-110P2
    ["ef2_metro_ii"] = { intro = 1975, retire = 1981, pack = "modern" }, -- Fairchild Metro II
    ["ef2_metro_23"] = { intro = 1992, retire = 2001, pack = "modern" }, -- Fairchild Metro 23
    ["ef2_cessna_402c"] = { intro = 1979, retire = 1985, pack = "modern" }, -- Cessna 402C
    ["ef2_cessna_208"] = { intro = 1985, retire = 2008, pack = "modern" }, -- Cessna 208 Caravan I
    ["ef2_bae_146_100"] = { intro = 1983, retire = 1993, pack = "modern" }, -- BAe 146-100
    ["ef2_bae_146_200"] = { intro = 1983, retire = 1993, pack = "modern" }, -- BAe 146-200
    ["ef2_bae_146_300"] = { intro = 1988, retire = 1993, pack = "modern" }, -- BAe 146-300
    ["ef2_jetstream_32"] = { intro = 1988, retire = 1993, pack = "modern" }, -- BAe Jetstream 32
    ["ef2_atr_42_320"] = { intro = 1988, retire = 1996, pack = "modern" }, -- ATR 42-320
    ["ef2_a320_100"] = { intro = 1988, retire = 1989, pack = "modern" }, -- Airbus A320-100
    ["ef2_a321_100"] = { intro = 1994, retire = 2003, pack = "modern" }, -- Airbus A321-100
    ["ef2_a319_100lr"] = { intro = 2003, retire = 2016, pack = "modern" }, -- Airbus A319-100LR
    ["ef2_a330_300_reg"] = { intro = 2015, retire = 2020, pack = "modern" }, -- Airbus A330-300 Regional
    ["ef2_atr_72_210"] = { intro = 1992, retire = 1999, pack = "modern" }, -- ATR 72-210
    ["ef2_f100_er"] = { intro = 1993, retire = 1997, pack = "modern" }, -- Fokker 100ER
    ["ef2_crj200lr"] = { intro = 1996, retire = 2006, pack = "modern" }, -- Bombardier CRJ200LR
    ["ef2_crj700er"] = { intro = 2001, retire = 2020, pack = "modern" }, -- Bombardier CRJ700ER
    ["ef2_crj900_ng"] = { intro = 2007, retire = 2020, pack = "modern" }, -- Bombardier CRJ900 NextGen
    ["ef2_md11_er"] = { intro = 1996, retire = 2000, pack = "modern" }, -- McDonnell Douglas MD-11ER
    ["ef2_erj145lr"] = { intro = 1998, retire = 2020, pack = "modern" }, -- Embraer ERJ-145LR
    ["ef2_erj145xr"] = { intro = 2002, retire = 2020, pack = "modern" }, -- Embraer ERJ-145XR
    ["ef2_b747_400er"] = { intro = 2002, retire = 2009, pack = "modern" }, -- Boeing 747-400ER
    ["ef2_ga8_airvan"] = { intro = 2000, retire = nil, pack = "modern" }, -- GippsAero GA8 Airvan
    ["ef2_kodiak_100"] = { intro = 2007, retire = nil, pack = "modern" }, -- Daher Kodiak 100
    ["ef2_tecnam_p2012"] = { intro = 2019, retire = nil, pack = "modern" }, -- Tecnam P2012 Traveller
    ["ef2_d328eco"] = { intro = 2027, retire = nil, pack = "modern" }, -- Deutsche Aircraft D328eco
    ["ef2_a220_300er"] = { intro = 2028, retire = nil, pack = "modern" }, -- Airbus A220-300ER
    ["ef2_es_30"] = { intro = 2028, retire = nil, pack = "modern" }, -- Heart Aerospace ES-30
    ["ef2_boom_overture"] = { intro = 2029, retire = nil, pack = "modern" }, -- Boom Overture
    ["ef2_atr_72_600_evo"] = { intro = 2030, retire = nil, pack = "modern" }, -- ATR 72-600 EVO
    ["ef2_embrasil_tp90"] = { intro = 2030, retire = nil, pack = "modern" }, -- Embraer Next-Gen TP90
    ["ef2_maeve_m80"] = { intro = 2031, retire = nil, pack = "modern" }, -- Maeve M80
    ["ef2_b797_6x"] = { intro = 2031, retire = nil, pack = "modern" }, -- Boeing 797-6 NMA-6X
    ["ef2_b797_7x"] = { intro = 2032, retire = nil, pack = "modern" }, -- Boeing 797-7 NMA-7X
    ["ef2_jetzero_z4"] = { intro = 2032, retire = nil, pack = "modern" }, -- JetZero Z4 BWB
    ["ef2_a350_1100"] = { intro = 2033, retire = nil, pack = "modern" }, -- Airbus A350-1100
    ["ef2_comac_c939"] = { intro = 2035, retire = nil, pack = "modern" }, -- COMAC C939
  },
}
