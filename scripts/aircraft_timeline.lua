-- Aircraft availability timeline; production status is assessed as of 2026.
-- intro = real-world EIS, or planned/projected EIS for an unbuilt variant.
-- retire = final new-build production year, not airline fleet retirement.
-- nil keeps current production and unbuilt/cancelled concepts available.
-- Conversion-only types use conversion programme dates, as noted below;
-- they have no new-build production interval. Estimates are marked inline.

return {
  TIMELINE_END_YEAR = 2030,
  AIRCRAFT = {
    -- ATR
    ["at43_art_42_300"] = { intro = 1985, retire = 1996 }, -- ATR 42-300
    ["at45_art_42_500"] = { intro = 1995, retire = 2012 }, -- ATR 42-500
    ["at46_art_42_600"] = { intro = 2012, retire = nil }, -- ATR 42-600
    ["at46_art_42_600s"] = { intro = 2025, retire = nil }, -- ATR 42-600S; Planned EIS; cancelled in 2024.
    ["at72_art_72_200"] = { intro = 1989, retire = 1997 }, -- ATR 72-200
    ["at75_art_72_500"] = { intro = 1997, retire = 2012 }, -- ATR 72-500; Estimated final variant production year.
    ["at76_art_72_600"] = { intro = 2011, retire = nil }, -- ATR 72-600

    -- Airbus
    ["a19n_aerelle_ae619nex"] = { intro = 2022, retire = nil }, -- Airbus A319neo
    ["a20n_aerelle_ae620nex"] = { intro = 2016, retire = nil }, -- Airbus A320neo
    ["a21n_aerelle_ae621lr"] = { intro = 2018, retire = nil }, -- Airbus A321LR
    ["a21n_aerelle_ae621nex"] = { intro = 2017, retire = nil }, -- Airbus A321neo
    ["a21n_aerelle_ae621xlr"] = { intro = 2024, retire = nil }, -- Airbus A321XLR
    ["a225_est_aerelle_ae520_500"] = { intro = 2029, retire = nil }, -- Airbus A220-500; Projected EIS.
    ["a306_aerelle_ae600_600r"] = { intro = 1988, retire = 2002 }, -- Airbus A300-600R; Passenger variant; excludes later A300 freighters.
    ["a30b_aerelle_ae600b2"] = { intro = 1974, retire = 1984 }, -- Airbus A300B2; Estimated final variant production year.
    ["a30b_aerelle_ae600b4"] = { intro = 1975, retire = 1984 }, -- Airbus A300B4
    ["a310_aerelle_ae610_200"] = { intro = 1983, retire = 1991 }, -- Airbus A310-200; Estimated final variant production year.
    ["a310_aerelle_ae610_300"] = { intro = 1986, retire = 1998 }, -- Airbus A310-300
    ["a318_aerelle_ae618"] = { intro = 2003, retire = 2013 }, -- Airbus A318
    ["a319_aerelle_ae619"] = { intro = 1996, retire = 2021 }, -- Airbus A319; A319ceo passenger variant.
    ["a320_aerelle_ae620"] = { intro = 1988, retire = 2021 }, -- Airbus A320; A320ceo.
    ["a321_aerelle_ae621"] = { intro = 1994, retire = 2022 }, -- Airbus A321; A321ceo.
    ["a332_aerelle_ae630_200"] = { intro = 1998, retire = 2019 }, -- Airbus A330-200; Passenger variant; excludes MRTT and freighters.
    ["a333_aerelle_ae630_300"] = { intro = 1994, retire = 2020 }, -- Airbus A330-300
    ["a338_aerelle_ae630_800"] = { intro = 2020, retire = nil }, -- Airbus A330-800neo
    ["a339_aerelle_ae630_900"] = { intro = 2018, retire = nil }, -- Airbus A330-900neo
    ["a342_aerelle_ae640_200"] = { intro = 1993, retire = 1998 }, -- Airbus A340-200
    ["a343_aerelle_ae640_300"] = { intro = 1993, retire = 2008 }, -- Airbus A340-300
    ["a345_aerelle_ae640_500"] = { intro = 2003, retire = 2011 }, -- Airbus A340-500
    ["a346_aerelle_ae640_600"] = { intro = 2002, retire = 2010 }, -- Airbus A340-600
    ["a358_aerelle_ae650_800"] = { intro = 2016, retire = nil }, -- Airbus A350-800; Planned EIS; cancelled variant.
    ["a359_aerelle_ae650_900"] = { intro = 2015, retire = nil }, -- Airbus A350-900
    ["a359_aerelle_ae650_900ulr"] = { intro = 2018, retire = nil }, -- Airbus A350-900ULR
    ["a35k_aerelle_ae650_1000"] = { intro = 2018, retire = nil }, -- Airbus A350-1000
    ["a35k_aerelle_ae650_1000ulr"] = { intro = 2027, retire = nil }, -- Airbus A350-1000ULR; Projected Project Sunrise EIS.
    ["a388_aerelle_ae680"] = { intro = 2020, retire = nil }, -- Airbus A380plus; Projected EIS; unbuilt proposal.
    ["a388_aerelle_ae680_800"] = { intro = 2007, retire = 2021 }, -- Airbus A380-800
    ["bcs1_aerelle_ae520_100"] = { intro = 2016, retire = nil }, -- Airbus A220-100
    ["bcs3_aerelle_ae520_300"] = { intro = 2016, retire = nil }, -- Airbus A220-300

    -- Airspeed
    ["as57_airglide_ambassador"] = { intro = 1952, retire = 1953 }, -- Airspeed Ambassador

    -- Antonov
    ["a140_antonyuk_140"] = { intro = 2002, retire = 2016 }, -- Antonov An-140
    ["a148_antonyuk_148_100"] = { intro = 2009, retire = 2018 }, -- Antonov An-148-100
    ["a158_antonyuk_158"] = { intro = 2013, retire = 2015 }, -- Antonov An-158
    ["a38_antonyuk_38"] = { intro = 1997, retire = 2001 }, -- Antonov An-38
    ["an10_antonyuk_10a"] = { intro = 1959, retire = 1960 }, -- Antonov An-10A
    ["an24_antonyuk_24rv"] = { intro = 1969, retire = 1979 }, -- Antonov An-24RV
    ["an24_antonyuk_24v"] = { intro = 1966, retire = 1969 }, -- Antonov An-24V
    ["an26_antonyuk_26b_passenger"] = { intro = 1981, retire = 1986 }, -- Antonov An-26B; Base An-26B production; passenger layouts are conversions.
    ["an72_antonyuk_72_passenger_configuration"] = { intro = 1985, retire = 1993 }, -- Antonov An-72; Base An-72 production; passenger layouts are conversions.

    -- Antonov/PZL Mielec
    ["a28_antonyuk_28"] = { intro = 1986, retire = 1993 }, -- Antonov An-28; Excludes the later PZL M28.

    -- Aérospatiale/BAC
    ["conc_aérostellaire_bau_entente"] = { intro = 1976, retire = 1979 }, -- Aérospatiale/BAC Concorde

    -- BAC
    ["ba11_bau_1_11_500"] = { intro = 1968, retire = 1989 }, -- BAC One-Eleven 500; Includes licensed ROMBAC production.

    -- Boeing
    ["b247_bellevue_247d"] = { intro = 1934, retire = 1934 }, -- Boeing 247D
    ["b2707_est_bellevue_2808_300"] = { intro = 1978, retire = nil }, -- Boeing 2707-300; Planned EIS; cancelled programme.
    ["b307_bellevue_307"] = { intro = 1940, retire = 1940 }, -- Boeing 307 Stratoliner
    ["b377_bellevue_377"] = { intro = 1949, retire = 1950 }, -- Boeing 377 Stratocruiser
    ["b37m_bellevue_838_mx_7"] = { intro = 2027, retire = nil }, -- Boeing 737 MAX 7; Projected EIS.
    ["b38m_bellevue_838_mx_8"] = { intro = 2017, retire = nil }, -- Boeing 737 MAX 8
    ["b38m_bellevue_838_mx_8_200"] = { intro = 2021, retire = nil }, -- Boeing 737 MAX 8-200
    ["b39m_bellevue_838_mx_9"] = { intro = 2018, retire = nil }, -- Boeing 737 MAX 9
    ["b3xm_bellevue_838_mx_10"] = { intro = 2027, retire = nil }, -- Boeing 737 MAX 10; Projected EIS.
    ["b701_bellevue_808_120"] = { intro = 1958, retire = 1960 }, -- Boeing 707-120; Original turbojet variant; excludes the 120B.
    ["b703_bellevue_808_320b"] = { intro = 1962, retire = 1979 }, -- Boeing 707-320B; Estimated final variant production year.
    ["b712_bellevue_818_200"] = { intro = 1999, retire = 2006 }, -- Boeing 717-200
    ["b720_bellevue_820b"] = { intro = 1961, retire = 1967 }, -- Boeing 720B
    ["b721_bellevue_828_100"] = { intro = 1964, retire = 1972 }, -- Boeing 727-100
    ["b722_bellevue_828_200_advanced"] = { intro = 1972, retire = 1984 }, -- Boeing 727-200 Advanced; Passenger variant.
    ["b731_bellevue_838_100"] = { intro = 1968, retire = 1969 }, -- Boeing 737-100
    ["b732_bellevue_838_200_advanced"] = { intro = 1971, retire = 1988 }, -- Boeing 737-200 Advanced
    ["b733_bellevue_838_300"] = { intro = 1984, retire = 1999 }, -- Boeing 737-300
    ["b734_bellevue_838_400"] = { intro = 1988, retire = 2000 }, -- Boeing 737-400
    ["b735_bellevue_838_500"] = { intro = 1990, retire = 1999 }, -- Boeing 737-500
    ["b736_bellevue_838_600"] = { intro = 1998, retire = 2012 }, -- Boeing 737-600
    ["b737_bellevue_838_700"] = { intro = 1997, retire = 2019 }, -- Boeing 737-700; Passenger variant; excludes BBJ and military derivatives.
    ["b737_bellevue_838_700er"] = { intro = 2007, retire = 2007 }, -- Boeing 737-700ER; Two aircraft built for ANA.
    ["b738_bellevue_838_800"] = { intro = 1998, retire = 2019 }, -- Boeing 737-800; Passenger variant; excludes P-8 and conversions.
    ["b739_bellevue_838_900"] = { intro = 2001, retire = 2006 }, -- Boeing 737-900
    ["b739_bellevue_838_900er"] = { intro = 2007, retire = 2019 }, -- Boeing 737-900ER
    ["b741_bellevue_848_100"] = { intro = 1970, retire = 1986 }, -- Boeing 747-100
    ["b742_bellevue_848_200b"] = { intro = 1971, retire = 1991 }, -- Boeing 747-200B
    ["b743_bellevue_848_300"] = { intro = 1983, retire = 1990 }, -- Boeing 747-300
    ["b744_bellevue_848_400"] = { intro = 1989, retire = 2005 }, -- Boeing 747-400; Passenger variant; excludes later freighters.
    ["b744_bellevue_848_400d"] = { intro = 1991, retire = 1995 }, -- Boeing 747-400D
    ["b748_bellevue_848_8i"] = { intro = 2012, retire = 2017 }, -- Boeing 747-8I; Passenger variant; excludes the 747-8F.
    ["b74s_bellevue_848sp"] = { intro = 1976, retire = 1989 }, -- Boeing 747SP
    ["b752_bellevue_858_200"] = { intro = 1983, retire = 2004 }, -- Boeing 757-200
    ["b752_bellevue_858_200er"] = { intro = 1986, retire = 2004 }, -- Boeing 757-200ER; Estimated EIS of increased-range 757-200; informal ER designation.
    ["b753_bellevue_858_300"] = { intro = 1999, retire = 2004 }, -- Boeing 757-300
    ["b762_bellevue_868_200er"] = { intro = 1984, retire = 2013 }, -- Boeing 767-200ER
    ["b763_bellevue_868_300"] = { intro = 1986, retire = 2000 }, -- Boeing 767-300; Original non-ER passenger variant.
    ["b763_bellevue_868_300er"] = { intro = 1988, retire = 2014 }, -- Boeing 767-300ER; Passenger variant; excludes the 767-300F.
    ["b764_bellevue_868_400er"] = { intro = 2000, retire = 2002 }, -- Boeing 767-400ER
    ["b772_bellevue_878_200"] = { intro = 1995, retire = 2007 }, -- Boeing 777-200
    ["b772_bellevue_878_200er"] = { intro = 1997, retire = 2013 }, -- Boeing 777-200ER
    ["b773_bellevue_878_300"] = { intro = 1998, retire = 2006 }, -- Boeing 777-300
    ["b778_bellevue_878_8"] = { intro = 2029, retire = nil }, -- Boeing 777-8; Projected EIS.
    ["b779_bellevue_878_9"] = { intro = 2027, retire = nil }, -- Boeing 777-9; Projected EIS.
    ["b77l_bellevue_878_200lr"] = { intro = 2006, retire = 2021 }, -- Boeing 777-200LR
    ["b77w_bellevue_878_300er"] = { intro = 2004, retire = 2024 }, -- Boeing 777-300ER; Estimated final passenger variant production year.
    ["b788_bellevue_888_8"] = { intro = 2011, retire = nil }, -- Boeing 787-8
    ["b789_bellevue_888_9"] = { intro = 2014, retire = nil }, -- Boeing 787-9
    ["b78x_bellevue_888_10"] = { intro = 2018, retire = nil }, -- Boeing 787-10

    -- Bombardier
    ["crj1_bonaventure_cr100"] = { intro = 1992, retire = 2001 }, -- Bombardier CRJ100
    ["crj2_bonaventure_cr200"] = { intro = 1996, retire = 2006 }, -- Bombardier CRJ200; Airline passenger production; excludes later business jets.

    -- Bristol
    ["brit_brisley_britannia_300"] = { intro = 1957, retire = 1960 }, -- Bristol Britannia 300

    -- British Aerospace
    ["atp_briton_atp"] = { intro = 1988, retire = 1996 }, -- BAe ATP
    ["js31_briton_js31"] = { intro = 1982, retire = 1993 }, -- BAe Jetstream 31
    ["js41_briton_js41"] = { intro = 1992, retire = 1997 }, -- BAe Jetstream 41
    ["rj1h_avrell_rj100"] = { intro = 1993, retire = 2001 }, -- Avro RJ100
    ["rj70_avrell_rj70"] = { intro = 1993, retire = 1997 }, -- Avro RJ70
    ["rj85_avrell_rj85"] = { intro = 1993, retire = 2002 }, -- Avro RJ85

    -- Britten-Norman
    ["bn2p_britton_newman_bn_2"] = { intro = 1967, retire = nil }, -- Britten-Norman BN-2 Islander

    -- CASA / Indonesian Aerospace
    ["c212_caesa_212_400"] = { intro = 1998, retire = 2013 }, -- CASA C-212-400 Aviocar; Excludes the later NC212i.
    ["cn35_caesa_235_220_civil"] = { intro = 1996, retire = nil }, -- CASA/IPTN CN-235-220

    -- Cessna
    ["c208_cesson_ce_208b_ex"] = { intro = 2013, retire = nil }, -- Cessna 208B Grand Caravan EX
    ["c408_cesson_ce_408_passenger"] = { intro = 2024, retire = nil }, -- Cessna 408 SkyCourier; Passenger variant EIS; freighter entered service in 2022.

    -- Convair
    ["cv88_conyers_880"] = { intro = 1960, retire = 1962 }, -- Convair 880
    ["cv99_conyers_990"] = { intro = 1962, retire = 1963 }, -- Convair 990
    ["cvlp_conyers_240"] = { intro = 1948, retire = 1954 }, -- Convair CV-240
    ["cvlt_conyers_580"] = { intro = 1960, retire = 1969 }, -- Convair CV-580; Conversion-only model; estimated conversion programme end.

    -- Dassault
    ["dmer_est_dassier_mercury_100"] = { intro = 1974, retire = 1975 }, -- Dassault Mercure 100

    -- De Havilland Canada
    ["dh8a_de_haverly_d8_100"] = { intro = 1984, retire = 2005 }, -- De Havilland Canada Dash 8-100
    ["dh8b_de_haverly_d8_200"] = { intro = 1995, retire = 2009 }, -- De Havilland Canada Dash 8-200
    ["dh8c_de_haverly_d8_300"] = { intro = 1989, retire = 2009 }, -- De Havilland Canada Dash 8-300
    ["dh8d_de_haverly_d8_400"] = { intro = 2000, retire = 2021 }, -- De Havilland Canada Dash 8-400; Production suspended in 2021; a restart would reopen availability.
    ["dhc7_de_haverly_d7"] = { intro = 1978, retire = 1988 }, -- De Havilland Canada Dash 7

    -- Dornier
    ["d228_dormeier_228_200"] = { intro = 1983, retire = 1998 }, -- Dornier 228-200; Original German production; excludes the later 228NG.
    ["d328_dormeier_328_100"] = { intro = 1993, retire = 2000 }, -- Dornier 328-100
    ["j328_dormeier_328j"] = { intro = 1999, retire = 2002 }, -- Dornier 328JET

    -- Douglas Aircraft Company
    ["dc3_dugald_dg3"] = { intro = 1936, retire = 1950 }, -- Douglas DC-3; Includes final postwar factory assemblies.
    ["dc4_dugald_dg4"] = { intro = 1946, retire = 1947 }, -- Douglas DC-4; Civil DC-4 EIS; military C-54 deliveries began in 1942.
    ["dc6_dugald_dg6b"] = { intro = 1951, retire = 1958 }, -- Douglas DC-6B
    ["dc7_dugald_dg7c"] = { intro = 1956, retire = 1958 }, -- Douglas DC-7C
    ["dc85_dugald_dg8_50"] = { intro = 1961, retire = 1968 }, -- Douglas DC-8-50
    ["dc85_dugald_dg8_55"] = { intro = 1964, retire = 1967 }, -- Douglas DC-8-55
    ["dc86_dugald_dg8_62"] = { intro = 1967, retire = 1972 }, -- Douglas DC-8-62
    ["dc86_dugald_dg8_63"] = { intro = 1968, retire = 1972 }, -- Douglas DC-8-63
    ["dc87_dugald_dg8_71"] = { intro = 1982, retire = 1988 }, -- Douglas DC-8-71; Conversion-only model; CFM56 conversion programme dates.
    ["dc87_dugald_dg8_73"] = { intro = 1982, retire = 1988 }, -- Douglas DC-8-73; Conversion-only model; CFM56 conversion programme dates.
    ["dc8_10_est_dugald_dg8_10"] = { intro = 1959, retire = 1960 }, -- Douglas DC-8-10
    ["dc91_dugald_dg9_10"] = { intro = 1965, retire = 1968 }, -- Douglas DC-9-10
    ["dc93_dugald_dg9_30"] = { intro = 1967, retire = 1982 }, -- Douglas DC-9-30
    ["dc94_dugald_dg9_40"] = { intro = 1968, retire = 1979 }, -- Douglas DC-9-40
    ["dc95_dugald_dg9_50"] = { intro = 1975, retire = 1982 }, -- Douglas DC-9-50

    -- Embraer
    ["e120_embrasil_e120_brasilia"] = { intro = 1985, retire = 2001 }, -- Embraer EMB 120 Brasilia; Main series production; later small orders used remaining airframes.
    ["e135_embrasil_e135"] = { intro = 1999, retire = 2020 }, -- Embraer ERJ-135; Estimated final airline variant production year.
    ["e135_embrasil_e140"] = { intro = 2001, retire = 2004 }, -- Embraer ERJ-140
    ["e145_embrasil_e145"] = { intro = 1997, retire = 2020 }, -- Embraer ERJ-145; Airline variant; excludes later military derivatives.
    ["e170_embrasil_e70"] = { intro = 2004, retire = 2021 }, -- Embraer E170; Estimated final variant production year.
    ["e170_embrasil_e70lr"] = { intro = 2004, retire = 2021 }, -- Embraer E170LR; Estimated final variant production year.
    ["e175_embrasil_e75"] = { intro = 2005, retire = nil }, -- Embraer E175
    ["e175_embrasil_e75lr"] = { intro = 2005, retire = nil }, -- Embraer E175LR
    ["e190_embrasil_e90"] = { intro = 2005, retire = 2021 }, -- Embraer E190; First-generation variant; excludes the E190-E2.
    ["e190_embrasil_e90ar"] = { intro = 2007, retire = 2021 }, -- Embraer E190AR; Estimated AR availability and final production years.
    ["e195_embrasil_e95"] = { intro = 2006, retire = 2019 }, -- Embraer E195; First-generation variant; excludes the E195-E2.
    ["e195_embrasil_e95ar"] = { intro = 2007, retire = 2019 }, -- Embraer E195AR; Estimated AR availability year.
    ["e290_embrasil_e90_2"] = { intro = 2018, retire = nil }, -- Embraer E190-E2
    ["e295_embrasil_e95_2"] = { intro = 2019, retire = nil }, -- Embraer E195-E2
    ["e75s_embrasil_e75_2"] = { intro = 2030, retire = nil }, -- Embraer E175-E2; Projected EIS after programme deferral; capped at 2030.

    -- Fairchild
    ["sw4_fairclough_sw4"] = { intro = 1972, retire = 2001 }, -- Fairchild Swearingen Metroliner

    -- Fairchild Dornier
    ["d1128_est_fairclough_dormeier_1128j"] = { intro = 2006, retire = nil }, -- Fairchild Dornier 1128JET; Projected EIS; unbuilt stretch.
    ["d728_est_fairclough_dormeier_728j"] = { intro = 2003, retire = nil }, -- Fairchild Dornier 728JET; Planned EIS; cancelled programme.
    ["d928_est_fairclough_dormeier_928j"] = { intro = 2005, retire = nil }, -- Fairchild Dornier 928JET; Planned EIS; cancelled stretch.

    -- Fokker
    ["f100_fokkens_100"] = { intro = 1988, retire = 1997 }, -- Fokker 100
    ["f27_fokkens_27"] = { intro = 1958, retire = 1987 }, -- Fokker F27 Friendship
    ["f28_fokkens_28_1000"] = { intro = 1969, retire = 1984 }, -- Fokker F28-1000; Estimated final variant production year.
    ["f28_fokkens_28_4000"] = { intro = 1976, retire = 1987 }, -- Fokker F28-4000
    ["f50_fokkens_50"] = { intro = 1987, retire = 1997 }, -- Fokker 50
    ["f70_fokkens_70"] = { intro = 1994, retire = 1997 }, -- Fokker 70

    -- Ford
    ["f3f_foss_trimotor_5_at"] = { intro = 1928, retire = 1933 }, -- Ford Trimotor 5-AT

    -- Hawker Siddeley
    ["tris_hawley_siddington_trident_3b"] = { intro = 1971, retire = 1975 }, -- Hawker Siddeley Trident 3B

    -- Handley Page
    ["dher_hensley_page_herald"] = { intro = 1961, retire = 1968 }, -- Handley Page Dart Herald

    -- Harbin Aircraft
    ["y12_hulan_y_12e_commuter"] = { intro = 2002, retire = nil }, -- Harbin Y-12E; Estimated initial operator service year.

    -- Ilyushin
    ["i114_ilyinsky_114_300"] = { intro = 2026, retire = nil }, -- Ilyushin Il-114-300; Projected EIS.
    ["il18_ilyinsky_18d"] = { intro = 1966, retire = 1969 }, -- Ilyushin Il-18D
    ["il62_ilyinsky_62m"] = { intro = 1974, retire = 2004 }, -- Ilyushin Il-62M; Includes the final low-rate factory completion.
    ["il86_ilyinsky_86"] = { intro = 1980, retire = 1997 }, -- Ilyushin Il-86
    ["il96_ilyinsky_96_300"] = { intro = 1993, retire = nil }, -- Ilyushin Il-96-300; Low-rate production, including government aircraft.
    ["il96_ilyinsky_96_400m"] = { intro = 2027, retire = nil }, -- Ilyushin Il-96-400M; Projected EIS.

    -- Let Kunovice
    ["l410_kunova_410_ng"] = { intro = 2018, retire = nil }, -- Let L-410 NG
    ["l410_kunova_410_uvp_e20"] = { intro = 1990, retire = nil }, -- Let L-410 UVP-E20

    -- Beechcraft
    ["b190_larchcraft_1900d"] = { intro = 1991, retire = 2002 }, -- Beechcraft 1900D

    -- Lockheed
    ["coni_lockhart_1049"] = { intro = 1951, retire = 1958 }, -- Lockheed L-1049 Super Constellation
    ["l101_lockhart_1011_1"] = { intro = 1972, retire = 1983 }, -- Lockheed L-1011-1 TriStar; Estimated final variant production year.
    ["l101_lockhart_1011_500"] = { intro = 1979, retire = 1984 }, -- Lockheed L-1011-500 TriStar
    ["l188_lockhart_188"] = { intro = 1959, retire = 1961 }, -- Lockheed L-188 Electra

    -- Martin
    ["m404_marwood_4_0_4"] = { intro = 1951, retire = 1953 }, -- Martin 4-0-4

    -- McDonnell Douglas
    ["dc10_mcconnell_dugald_dg10_10"] = { intro = 1971, retire = 1981 }, -- McDonnell Douglas DC-10-10
    ["dc10_mcconnell_dugald_dg10_30"] = { intro = 1972, retire = 1988 }, -- McDonnell Douglas DC-10-30; Passenger variant; excludes the later MD-10 conversions.
    ["dc10_mcconnell_dugald_dg10_40"] = { intro = 1972, retire = 1986 }, -- McDonnell Douglas DC-10-40
    ["md11_mcconnell_dugald_mc11"] = { intro = 1990, retire = 1998 }, -- McDonnell Douglas MD-11; Passenger variant; new-build freighters continued to 2000.
    ["md81_mcconnell_dugald_mc81"] = { intro = 1980, retire = 1994 }, -- McDonnell Douglas MD-81
    ["md82_mcconnell_dugald_mc82"] = { intro = 1981, retire = 1997 }, -- McDonnell Douglas MD-82
    ["md83_mcconnell_dugald_mc83"] = { intro = 1985, retire = 1999 }, -- McDonnell Douglas MD-83
    ["md87_mcconnell_dugald_mc87"] = { intro = 1987, retire = 1992 }, -- McDonnell Douglas MD-87
    ["md90_mcconnell_dugald_mc90_30"] = { intro = 1995, retire = 2000 }, -- McDonnell Douglas MD-90-30

    -- Mitsubishi Aircraft
    ["mrj7_minakami_m100"] = { intro = 2023, retire = nil }, -- Mitsubishi SpaceJet M100; Planned EIS; cancelled programme.
    ["mrj9_minakami_m90"] = { intro = 2020, retire = nil }, -- Mitsubishi SpaceJet M90; Planned EIS; cancelled programme.

    -- MHI RJ Aviation
    ["crj7_bonaventure_cr550"] = { intro = 2019, retire = 2020 }, -- Bombardier CRJ550; Conversion-only model; cutoff uses the donor CRJ700 production line.
    ["crj7_bonaventure_cr700"] = { intro = 2001, retire = 2020 }, -- Bombardier CRJ700; Estimated final variant production year.
    ["crj7_bonaventure_cr705"] = { intro = 2005, retire = 2006 }, -- Bombardier CRJ705
    ["crj9_bonaventure_cr900"] = { intro = 2003, retire = 2021 }, -- Bombardier CRJ900
    ["crjx_bonaventure_cr1000"] = { intro = 2010, retire = 2018 }, -- Bombardier CRJ1000

    -- NAL/HAL
    ["sara_est_harl_narl_saras_mk2_commuter"] = { intro = 2028, retire = nil }, -- NAL Saras Mk2; Projected EIS.

    -- Indonesian Aerospace
    ["n219_nusa_n219_nurtanio"] = { intro = 2026, retire = nil }, -- Indonesian Aerospace N-219 Nurtanio; Projected airline EIS; certification was in 2020.
    ["n245_est_nusa_n245"] = { intro = 2028, retire = nil }, -- Indonesian Aerospace N-245; Projected EIS.
    ["n250_nusa_n250_100"] = { intro = 1998, retire = nil }, -- IPTN N-250-100; Planned EIS; cancelled programme.
    ["n250_nusa_n250_200"] = { intro = 2000, retire = nil }, -- IPTN N-250-200; Projected EIS of unbuilt stretch.

    -- Pilatus
    ["pc12_piora_pi_12_ngx_commuter"] = { intro = 2020, retire = 2025 }, -- Pilatus PC-12 NGX; Replaced in production by the PC-12 PRO.
    ["pc24_piora_pi_24_airline_shuttle"] = { intro = 2018, retire = nil }, -- Pilatus PC-24

    -- COMAC
    ["aj27_sinac_909_700"] = { intro = 2016, retire = nil }, -- COMAC C909-700; Original ARJ21-700 EIS; C909 rebranding does not reset it.
    ["aj27_sinac_909_900_stretch"] = { intro = 2028, retire = nil }, -- COMAC C909-900; Projected EIS of unbuilt stretch.
    ["c919_sinac_919_100"] = { intro = 2023, retire = nil }, -- COMAC C919-100
    ["c919_sinac_919_100er"] = { intro = 2023, retire = nil }, -- COMAC C919-100ER
    ["c919_sinac_919_800_stretch"] = { intro = 2030, retire = nil }, -- COMAC C919-800; Projected stretch EIS, capped at 2030.
    ["c929_est_sinac_929_500"] = { intro = 2030, retire = nil }, -- COMAC C929-500; Projected EIS, capped at 2030.
    ["c929_est_sinac_929_600"] = { intro = 2030, retire = nil }, -- COMAC C929-600; Projected EIS, capped at 2030.
    ["c929_est_sinac_929_700"] = { intro = 2030, retire = nil }, -- COMAC C929-700; Projected EIS, capped at 2030.

    -- Sud Aviation
    ["s210_sault_celestine_12"] = { intro = 1972, retire = 1972 }, -- Sud Aviation Caravelle 12
    ["s210_sault_celestine_iii"] = { intro = 1960, retire = 1970 }, -- Sud Aviation Caravelle III; Estimated final variant production year.

    -- Short Brothers
    ["sc7_shore_sc_7"] = { intro = 1965, retire = 1986 }, -- Short SC.7 Skyvan
    ["sh33_shore_330"] = { intro = 1976, retire = 1992 }, -- Short 330
    ["sh36_shore_360"] = { intro = 1982, retire = 1991 }, -- Short 360

    -- Sukhoi/UAC
    ["su95_sushkin_100_95b"] = { intro = 2011, retire = 2022 }, -- Sukhoi Superjet 100-95B; Original SaM146 version; excludes the new SJ-100.
    ["su95_sushkin_100lr"] = { intro = 2014, retire = 2022 }, -- Sukhoi Superjet 100LR; Original SaM146 version; excludes the new SJ-100.

    -- Saab
    ["sb20_svahn_2000"] = { intro = 1994, retire = 1999 }, -- Saab 2000
    ["sf34_svahn_340a"] = { intro = 1984, retire = 1989 }, -- Saab 340A
    ["sf34_svahn_340b"] = { intro = 1989, retire = 1999 }, -- Saab 340B

    -- Tupolev
    ["t104_tupikov_104b"] = { intro = 1959, retire = 1960 }, -- Tupolev Tu-104B
    ["t114_tupikov_114"] = { intro = 1961, retire = 1963 }, -- Tupolev Tu-114
    ["t124_tupikov_124"] = { intro = 1962, retire = 1965 }, -- Tupolev Tu-124
    ["t134_tupikov_134a"] = { intro = 1970, retire = 1984 }, -- Tupolev Tu-134A
    ["t144_tupikov_144d"] = { intro = 1979, retire = 1983 }, -- Tupolev Tu-144D; Planned service year; no regular passenger service by this variant.
    ["t154_tupikov_154m"] = { intro = 1984, retire = 2013 }, -- Tupolev Tu-154M
    ["t204_tupikov_204_100"] = { intro = 1995, retire = 2012 }, -- Tupolev Tu-204-100; Estimated final variant production year.
    ["t204_tupikov_204_300"] = { intro = 2005, retire = 2013 }, -- Tupolev Tu-204-300
    ["t214_tupikov_214"] = { intro = 2001, retire = nil }, -- Tupolev Tu-214
    ["t334_tupikov_334"] = { intro = 2004, retire = nil }, -- Tupolev Tu-334; Planned EIS; cancelled programme.

    -- Vickers
    ["vang_vickridge_vanguard"] = { intro = 1961, retire = 1964 }, -- Vickers Vanguard
    ["vc10_vickridge_vc10"] = { intro = 1964, retire = 1970 }, -- Vickers VC10; Includes the Super VC10 in this generic model designation.
    ["visc_vickridge_viscount_800"] = { intro = 1957, retire = 1964 }, -- Vickers Viscount 800

    -- Viking Air
    ["dhc2_vinland_dh2t_turbo_commuter"] = { intro = 1989, retire = nil }, -- Viking DHC-2T Turbo Beaver; Conversion-only model; conversions remain available.
    ["dhc6_de_haverly_dh6_300"] = { intro = 1969, retire = 1988 }, -- De Havilland Canada DHC-6-300 Twin Otter
    ["dhc6_de_haverly_dh6_400"] = { intro = 2010, retire = nil }, -- Viking DHC-6-400 Twin Otter

    -- Xi'an Aircraft
    ["ma60_xijing_ark_60"] = { intro = 2000, retire = nil }, -- Xi'an MA60
    ["ma7_xijing_ark_700"] = { intro = 2028, retire = nil }, -- Xi'an MA700; Projected EIS.

    -- Yakovlev/UAC
    ["mc21_yakunin_21_310"] = { intro = 2026, retire = nil }, -- Yakovlev MC-21-310; Projected EIS.
    ["yk40_yakunin_40"] = { intro = 1968, retire = 1981 }, -- Yakovlev Yak-40
    ["yk42_yakunin_42d"] = { intro = 1988, retire = 2003 }, -- Yakovlev Yak-42D
  },
}
