// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 80105-80199 (sweep tables, extensions), 80524-80570 (tables, codeunits 80538-80541, 80557, 80559)
// Probe: AL Runner issue 10600 cells M1-M3: size of BC's insert buffer, what switches it off, which statements send the waiting rows.
// Measured on BC 27.5, 28.5 and 29.0 on Linux (standalone app; value = majority of the three runs; the only differences are another session's write
// adding one to a rise, so every test runs up to four times). Names: x-rises = Insert number:+rise of LastUsedRowVersion(); x-first, x-size, x-gap =
// first rising Insert, commonest rise, commonest distance (many Inserts); x-commit = rise at the Commit().
// - Batch size depends on the number of table fields (extension fields count; FlowFields and disabled fields do not; the field type does not):
//   up to 44 fields 5, 45 to 60 4, 61 to 94 3, 95 to 194 2, 195 and more 1 (no waiting). Record and RecordRef alike.
// - 1 field, Text[2048] and Guid, 1 and 3 table extensions, Media, MediaSet, DataPerCompany = false: batch 5, empty or holding committed rows.
// - Nothing in the Switches tests turns buffering off: key on SystemRowVersion (table, extension), SIFT key, SQLTimestamp field, OnInsert (empty or
//   body), table event subscribers, global OnDatabaseInsert subscriber, Insert(true), Insert(false, true), RecordRef.Insert(), Insert in OnValidate.
// - Senders (1, 2 and 4 waiting rows, all ReadIsolation levels, with and without a SystemRowVersion filter or key): Get, FindFirst, FindSet, FindLast,
//   Next, Count, IsEmpty, CalcSums, FindSet(true), SetAutoCalcFields find, MarkedOnly find, LockTable then find, RecordRef Find('-'),
//   FieldRef.CalcSum all send. CalcFields of a FlowField over another table does not.
// - Media/MediaSet with an imported stream: raw rises only (see the Imported tests), not explained.
// Not measured: extensions of two apps, field types at the 44/45 boundary, M4 to M11. Not compiled in the corpus app yet.
// BC versions: 27+

table 80524 "RVM Narrow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80525 "RVM Wide60"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80526 "RVM Wide300"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
        field(197; F197; Integer) { }
        field(198; F198; Text[30]) { }
        field(199; F199; Integer) { }
        field(200; F200; Text[30]) { }
        field(201; F201; Integer) { }
        field(202; F202; Text[30]) { }
        field(203; F203; Integer) { }
        field(204; F204; Text[30]) { }
        field(205; F205; Integer) { }
        field(206; F206; Text[30]) { }
        field(207; F207; Integer) { }
        field(208; F208; Text[30]) { }
        field(209; F209; Integer) { }
        field(210; F210; Text[30]) { }
        field(211; F211; Integer) { }
        field(212; F212; Text[30]) { }
        field(213; F213; Integer) { }
        field(214; F214; Text[30]) { }
        field(215; F215; Integer) { }
        field(216; F216; Text[30]) { }
        field(217; F217; Integer) { }
        field(218; F218; Text[30]) { }
        field(219; F219; Integer) { }
        field(220; F220; Text[30]) { }
        field(221; F221; Integer) { }
        field(222; F222; Text[30]) { }
        field(223; F223; Integer) { }
        field(224; F224; Text[30]) { }
        field(225; F225; Integer) { }
        field(226; F226; Text[30]) { }
        field(227; F227; Integer) { }
        field(228; F228; Text[30]) { }
        field(229; F229; Integer) { }
        field(230; F230; Text[30]) { }
        field(231; F231; Integer) { }
        field(232; F232; Text[30]) { }
        field(233; F233; Integer) { }
        field(234; F234; Text[30]) { }
        field(235; F235; Integer) { }
        field(236; F236; Text[30]) { }
        field(237; F237; Integer) { }
        field(238; F238; Text[30]) { }
        field(239; F239; Integer) { }
        field(240; F240; Text[30]) { }
        field(241; F241; Integer) { }
        field(242; F242; Text[30]) { }
        field(243; F243; Integer) { }
        field(244; F244; Text[30]) { }
        field(245; F245; Integer) { }
        field(246; F246; Text[30]) { }
        field(247; F247; Integer) { }
        field(248; F248; Text[30]) { }
        field(249; F249; Integer) { }
        field(250; F250; Text[30]) { }
        field(251; F251; Integer) { }
        field(252; F252; Text[30]) { }
        field(253; F253; Integer) { }
        field(254; F254; Text[30]) { }
        field(255; F255; Integer) { }
        field(256; F256; Text[30]) { }
        field(257; F257; Integer) { }
        field(258; F258; Text[30]) { }
        field(259; F259; Integer) { }
        field(260; F260; Text[30]) { }
        field(261; F261; Integer) { }
        field(262; F262; Text[30]) { }
        field(263; F263; Integer) { }
        field(264; F264; Text[30]) { }
        field(265; F265; Integer) { }
        field(266; F266; Text[30]) { }
        field(267; F267; Integer) { }
        field(268; F268; Text[30]) { }
        field(269; F269; Integer) { }
        field(270; F270; Text[30]) { }
        field(271; F271; Integer) { }
        field(272; F272; Text[30]) { }
        field(273; F273; Integer) { }
        field(274; F274; Text[30]) { }
        field(275; F275; Integer) { }
        field(276; F276; Text[30]) { }
        field(277; F277; Integer) { }
        field(278; F278; Text[30]) { }
        field(279; F279; Integer) { }
        field(280; F280; Text[30]) { }
        field(281; F281; Integer) { }
        field(282; F282; Text[30]) { }
        field(283; F283; Integer) { }
        field(284; F284; Text[30]) { }
        field(285; F285; Integer) { }
        field(286; F286; Text[30]) { }
        field(287; F287; Integer) { }
        field(288; F288; Text[30]) { }
        field(289; F289; Integer) { }
        field(290; F290; Text[30]) { }
        field(291; F291; Integer) { }
        field(292; F292; Text[30]) { }
        field(293; F293; Integer) { }
        field(294; F294; Text[30]) { }
        field(295; F295; Integer) { }
        field(296; F296; Text[30]) { }
        field(297; F297; Integer) { }
        field(298; F298; Text[30]) { }
        field(299; F299; Integer) { }
        field(300; F300; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80527 "RVM Long"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Big; Text[2048]) { }
        field(3; Ident; Guid) { }
        field(4; Notes; Text[250]) { }
        field(5; Amount; Decimal) { }
        field(6; Stamped; DateTime) { }
        field(7; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80528 "RVM Ext Base 1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 80529 "RVM Ext One" extends "RVM Ext Base 1"
{
    fields
    {
        field(80529; ExtA; Integer) { }
        field(80530; ExtB; Text[50]) { }
    }
}

table 80530 "RVM Ext Base 3"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 80531 "RVM Ext Three 1" extends "RVM Ext Base 3"
{
    fields
    {
        field(80531; ExtA1; Integer) { }
    }
}

tableextension 80532 "RVM Ext Three 2" extends "RVM Ext Base 3"
{
    fields
    {
        field(80532; ExtA2; Integer) { }
    }
}

tableextension 80533 "RVM Ext Three 3" extends "RVM Ext Base 3"
{
    fields
    {
        field(80533; ExtA3; Integer) { }
    }
}

table 80534 "RVM MediaSet"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80535 "RVM Media"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80536 "RVM No Company"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80105 "RVM Sweep Mixed 010"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80106 "RVM Sweep Mixed 020"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80107 "RVM Sweep Mixed 030"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80108 "RVM Sweep Mixed 040"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80109 "RVM Sweep Mixed 050"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80110 "RVM Sweep Mixed 055"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80111 "RVM Sweep Mixed 058"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80112 "RVM Sweep Mixed 060"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80113 "RVM Sweep Mixed 062"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80114 "RVM Sweep Mixed 064"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80115 "RVM Sweep Mixed 070"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80116 "RVM Sweep Mixed 080"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80117 "RVM Sweep Mixed 090"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80118 "RVM Sweep Mixed 100"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80119 "RVM Sweep Mixed 120"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80120 "RVM Sweep Mixed 150"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80121 "RVM Sweep Mixed 180"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80122 "RVM Sweep Mixed 200"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
        field(197; F197; Integer) { }
        field(198; F198; Text[30]) { }
        field(199; F199; Integer) { }
        field(200; F200; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80123 "RVM Sweep Mixed 250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
        field(197; F197; Integer) { }
        field(198; F198; Text[30]) { }
        field(199; F199; Integer) { }
        field(200; F200; Text[30]) { }
        field(201; F201; Integer) { }
        field(202; F202; Text[30]) { }
        field(203; F203; Integer) { }
        field(204; F204; Text[30]) { }
        field(205; F205; Integer) { }
        field(206; F206; Text[30]) { }
        field(207; F207; Integer) { }
        field(208; F208; Text[30]) { }
        field(209; F209; Integer) { }
        field(210; F210; Text[30]) { }
        field(211; F211; Integer) { }
        field(212; F212; Text[30]) { }
        field(213; F213; Integer) { }
        field(214; F214; Text[30]) { }
        field(215; F215; Integer) { }
        field(216; F216; Text[30]) { }
        field(217; F217; Integer) { }
        field(218; F218; Text[30]) { }
        field(219; F219; Integer) { }
        field(220; F220; Text[30]) { }
        field(221; F221; Integer) { }
        field(222; F222; Text[30]) { }
        field(223; F223; Integer) { }
        field(224; F224; Text[30]) { }
        field(225; F225; Integer) { }
        field(226; F226; Text[30]) { }
        field(227; F227; Integer) { }
        field(228; F228; Text[30]) { }
        field(229; F229; Integer) { }
        field(230; F230; Text[30]) { }
        field(231; F231; Integer) { }
        field(232; F232; Text[30]) { }
        field(233; F233; Integer) { }
        field(234; F234; Text[30]) { }
        field(235; F235; Integer) { }
        field(236; F236; Text[30]) { }
        field(237; F237; Integer) { }
        field(238; F238; Text[30]) { }
        field(239; F239; Integer) { }
        field(240; F240; Text[30]) { }
        field(241; F241; Integer) { }
        field(242; F242; Text[30]) { }
        field(243; F243; Integer) { }
        field(244; F244; Text[30]) { }
        field(245; F245; Integer) { }
        field(246; F246; Text[30]) { }
        field(247; F247; Integer) { }
        field(248; F248; Text[30]) { }
        field(249; F249; Integer) { }
        field(250; F250; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80124 "RVM Sweep Mixed 300"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
        field(197; F197; Integer) { }
        field(198; F198; Text[30]) { }
        field(199; F199; Integer) { }
        field(200; F200; Text[30]) { }
        field(201; F201; Integer) { }
        field(202; F202; Text[30]) { }
        field(203; F203; Integer) { }
        field(204; F204; Text[30]) { }
        field(205; F205; Integer) { }
        field(206; F206; Text[30]) { }
        field(207; F207; Integer) { }
        field(208; F208; Text[30]) { }
        field(209; F209; Integer) { }
        field(210; F210; Text[30]) { }
        field(211; F211; Integer) { }
        field(212; F212; Text[30]) { }
        field(213; F213; Integer) { }
        field(214; F214; Text[30]) { }
        field(215; F215; Integer) { }
        field(216; F216; Text[30]) { }
        field(217; F217; Integer) { }
        field(218; F218; Text[30]) { }
        field(219; F219; Integer) { }
        field(220; F220; Text[30]) { }
        field(221; F221; Integer) { }
        field(222; F222; Text[30]) { }
        field(223; F223; Integer) { }
        field(224; F224; Text[30]) { }
        field(225; F225; Integer) { }
        field(226; F226; Text[30]) { }
        field(227; F227; Integer) { }
        field(228; F228; Text[30]) { }
        field(229; F229; Integer) { }
        field(230; F230; Text[30]) { }
        field(231; F231; Integer) { }
        field(232; F232; Text[30]) { }
        field(233; F233; Integer) { }
        field(234; F234; Text[30]) { }
        field(235; F235; Integer) { }
        field(236; F236; Text[30]) { }
        field(237; F237; Integer) { }
        field(238; F238; Text[30]) { }
        field(239; F239; Integer) { }
        field(240; F240; Text[30]) { }
        field(241; F241; Integer) { }
        field(242; F242; Text[30]) { }
        field(243; F243; Integer) { }
        field(244; F244; Text[30]) { }
        field(245; F245; Integer) { }
        field(246; F246; Text[30]) { }
        field(247; F247; Integer) { }
        field(248; F248; Text[30]) { }
        field(249; F249; Integer) { }
        field(250; F250; Text[30]) { }
        field(251; F251; Integer) { }
        field(252; F252; Text[30]) { }
        field(253; F253; Integer) { }
        field(254; F254; Text[30]) { }
        field(255; F255; Integer) { }
        field(256; F256; Text[30]) { }
        field(257; F257; Integer) { }
        field(258; F258; Text[30]) { }
        field(259; F259; Integer) { }
        field(260; F260; Text[30]) { }
        field(261; F261; Integer) { }
        field(262; F262; Text[30]) { }
        field(263; F263; Integer) { }
        field(264; F264; Text[30]) { }
        field(265; F265; Integer) { }
        field(266; F266; Text[30]) { }
        field(267; F267; Integer) { }
        field(268; F268; Text[30]) { }
        field(269; F269; Integer) { }
        field(270; F270; Text[30]) { }
        field(271; F271; Integer) { }
        field(272; F272; Text[30]) { }
        field(273; F273; Integer) { }
        field(274; F274; Text[30]) { }
        field(275; F275; Integer) { }
        field(276; F276; Text[30]) { }
        field(277; F277; Integer) { }
        field(278; F278; Text[30]) { }
        field(279; F279; Integer) { }
        field(280; F280; Text[30]) { }
        field(281; F281; Integer) { }
        field(282; F282; Text[30]) { }
        field(283; F283; Integer) { }
        field(284; F284; Text[30]) { }
        field(285; F285; Integer) { }
        field(286; F286; Text[30]) { }
        field(287; F287; Integer) { }
        field(288; F288; Text[30]) { }
        field(289; F289; Integer) { }
        field(290; F290; Text[30]) { }
        field(291; F291; Integer) { }
        field(292; F292; Text[30]) { }
        field(293; F293; Integer) { }
        field(294; F294; Text[30]) { }
        field(295; F295; Integer) { }
        field(296; F296; Text[30]) { }
        field(297; F297; Integer) { }
        field(298; F298; Text[30]) { }
        field(299; F299; Integer) { }
        field(300; F300; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80125 "RVM Sweep Int 060"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Integer) { }
        field(3; F003; Integer) { }
        field(4; F004; Integer) { }
        field(5; F005; Integer) { }
        field(6; F006; Integer) { }
        field(7; F007; Integer) { }
        field(8; F008; Integer) { }
        field(9; F009; Integer) { }
        field(10; F010; Integer) { }
        field(11; F011; Integer) { }
        field(12; F012; Integer) { }
        field(13; F013; Integer) { }
        field(14; F014; Integer) { }
        field(15; F015; Integer) { }
        field(16; F016; Integer) { }
        field(17; F017; Integer) { }
        field(18; F018; Integer) { }
        field(19; F019; Integer) { }
        field(20; F020; Integer) { }
        field(21; F021; Integer) { }
        field(22; F022; Integer) { }
        field(23; F023; Integer) { }
        field(24; F024; Integer) { }
        field(25; F025; Integer) { }
        field(26; F026; Integer) { }
        field(27; F027; Integer) { }
        field(28; F028; Integer) { }
        field(29; F029; Integer) { }
        field(30; F030; Integer) { }
        field(31; F031; Integer) { }
        field(32; F032; Integer) { }
        field(33; F033; Integer) { }
        field(34; F034; Integer) { }
        field(35; F035; Integer) { }
        field(36; F036; Integer) { }
        field(37; F037; Integer) { }
        field(38; F038; Integer) { }
        field(39; F039; Integer) { }
        field(40; F040; Integer) { }
        field(41; F041; Integer) { }
        field(42; F042; Integer) { }
        field(43; F043; Integer) { }
        field(44; F044; Integer) { }
        field(45; F045; Integer) { }
        field(46; F046; Integer) { }
        field(47; F047; Integer) { }
        field(48; F048; Integer) { }
        field(49; F049; Integer) { }
        field(50; F050; Integer) { }
        field(51; F051; Integer) { }
        field(52; F052; Integer) { }
        field(53; F053; Integer) { }
        field(54; F054; Integer) { }
        field(55; F055; Integer) { }
        field(56; F056; Integer) { }
        field(57; F057; Integer) { }
        field(58; F058; Integer) { }
        field(59; F059; Integer) { }
        field(60; F060; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80126 "RVM Sweep Int 300"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Integer) { }
        field(3; F003; Integer) { }
        field(4; F004; Integer) { }
        field(5; F005; Integer) { }
        field(6; F006; Integer) { }
        field(7; F007; Integer) { }
        field(8; F008; Integer) { }
        field(9; F009; Integer) { }
        field(10; F010; Integer) { }
        field(11; F011; Integer) { }
        field(12; F012; Integer) { }
        field(13; F013; Integer) { }
        field(14; F014; Integer) { }
        field(15; F015; Integer) { }
        field(16; F016; Integer) { }
        field(17; F017; Integer) { }
        field(18; F018; Integer) { }
        field(19; F019; Integer) { }
        field(20; F020; Integer) { }
        field(21; F021; Integer) { }
        field(22; F022; Integer) { }
        field(23; F023; Integer) { }
        field(24; F024; Integer) { }
        field(25; F025; Integer) { }
        field(26; F026; Integer) { }
        field(27; F027; Integer) { }
        field(28; F028; Integer) { }
        field(29; F029; Integer) { }
        field(30; F030; Integer) { }
        field(31; F031; Integer) { }
        field(32; F032; Integer) { }
        field(33; F033; Integer) { }
        field(34; F034; Integer) { }
        field(35; F035; Integer) { }
        field(36; F036; Integer) { }
        field(37; F037; Integer) { }
        field(38; F038; Integer) { }
        field(39; F039; Integer) { }
        field(40; F040; Integer) { }
        field(41; F041; Integer) { }
        field(42; F042; Integer) { }
        field(43; F043; Integer) { }
        field(44; F044; Integer) { }
        field(45; F045; Integer) { }
        field(46; F046; Integer) { }
        field(47; F047; Integer) { }
        field(48; F048; Integer) { }
        field(49; F049; Integer) { }
        field(50; F050; Integer) { }
        field(51; F051; Integer) { }
        field(52; F052; Integer) { }
        field(53; F053; Integer) { }
        field(54; F054; Integer) { }
        field(55; F055; Integer) { }
        field(56; F056; Integer) { }
        field(57; F057; Integer) { }
        field(58; F058; Integer) { }
        field(59; F059; Integer) { }
        field(60; F060; Integer) { }
        field(61; F061; Integer) { }
        field(62; F062; Integer) { }
        field(63; F063; Integer) { }
        field(64; F064; Integer) { }
        field(65; F065; Integer) { }
        field(66; F066; Integer) { }
        field(67; F067; Integer) { }
        field(68; F068; Integer) { }
        field(69; F069; Integer) { }
        field(70; F070; Integer) { }
        field(71; F071; Integer) { }
        field(72; F072; Integer) { }
        field(73; F073; Integer) { }
        field(74; F074; Integer) { }
        field(75; F075; Integer) { }
        field(76; F076; Integer) { }
        field(77; F077; Integer) { }
        field(78; F078; Integer) { }
        field(79; F079; Integer) { }
        field(80; F080; Integer) { }
        field(81; F081; Integer) { }
        field(82; F082; Integer) { }
        field(83; F083; Integer) { }
        field(84; F084; Integer) { }
        field(85; F085; Integer) { }
        field(86; F086; Integer) { }
        field(87; F087; Integer) { }
        field(88; F088; Integer) { }
        field(89; F089; Integer) { }
        field(90; F090; Integer) { }
        field(91; F091; Integer) { }
        field(92; F092; Integer) { }
        field(93; F093; Integer) { }
        field(94; F094; Integer) { }
        field(95; F095; Integer) { }
        field(96; F096; Integer) { }
        field(97; F097; Integer) { }
        field(98; F098; Integer) { }
        field(99; F099; Integer) { }
        field(100; F100; Integer) { }
        field(101; F101; Integer) { }
        field(102; F102; Integer) { }
        field(103; F103; Integer) { }
        field(104; F104; Integer) { }
        field(105; F105; Integer) { }
        field(106; F106; Integer) { }
        field(107; F107; Integer) { }
        field(108; F108; Integer) { }
        field(109; F109; Integer) { }
        field(110; F110; Integer) { }
        field(111; F111; Integer) { }
        field(112; F112; Integer) { }
        field(113; F113; Integer) { }
        field(114; F114; Integer) { }
        field(115; F115; Integer) { }
        field(116; F116; Integer) { }
        field(117; F117; Integer) { }
        field(118; F118; Integer) { }
        field(119; F119; Integer) { }
        field(120; F120; Integer) { }
        field(121; F121; Integer) { }
        field(122; F122; Integer) { }
        field(123; F123; Integer) { }
        field(124; F124; Integer) { }
        field(125; F125; Integer) { }
        field(126; F126; Integer) { }
        field(127; F127; Integer) { }
        field(128; F128; Integer) { }
        field(129; F129; Integer) { }
        field(130; F130; Integer) { }
        field(131; F131; Integer) { }
        field(132; F132; Integer) { }
        field(133; F133; Integer) { }
        field(134; F134; Integer) { }
        field(135; F135; Integer) { }
        field(136; F136; Integer) { }
        field(137; F137; Integer) { }
        field(138; F138; Integer) { }
        field(139; F139; Integer) { }
        field(140; F140; Integer) { }
        field(141; F141; Integer) { }
        field(142; F142; Integer) { }
        field(143; F143; Integer) { }
        field(144; F144; Integer) { }
        field(145; F145; Integer) { }
        field(146; F146; Integer) { }
        field(147; F147; Integer) { }
        field(148; F148; Integer) { }
        field(149; F149; Integer) { }
        field(150; F150; Integer) { }
        field(151; F151; Integer) { }
        field(152; F152; Integer) { }
        field(153; F153; Integer) { }
        field(154; F154; Integer) { }
        field(155; F155; Integer) { }
        field(156; F156; Integer) { }
        field(157; F157; Integer) { }
        field(158; F158; Integer) { }
        field(159; F159; Integer) { }
        field(160; F160; Integer) { }
        field(161; F161; Integer) { }
        field(162; F162; Integer) { }
        field(163; F163; Integer) { }
        field(164; F164; Integer) { }
        field(165; F165; Integer) { }
        field(166; F166; Integer) { }
        field(167; F167; Integer) { }
        field(168; F168; Integer) { }
        field(169; F169; Integer) { }
        field(170; F170; Integer) { }
        field(171; F171; Integer) { }
        field(172; F172; Integer) { }
        field(173; F173; Integer) { }
        field(174; F174; Integer) { }
        field(175; F175; Integer) { }
        field(176; F176; Integer) { }
        field(177; F177; Integer) { }
        field(178; F178; Integer) { }
        field(179; F179; Integer) { }
        field(180; F180; Integer) { }
        field(181; F181; Integer) { }
        field(182; F182; Integer) { }
        field(183; F183; Integer) { }
        field(184; F184; Integer) { }
        field(185; F185; Integer) { }
        field(186; F186; Integer) { }
        field(187; F187; Integer) { }
        field(188; F188; Integer) { }
        field(189; F189; Integer) { }
        field(190; F190; Integer) { }
        field(191; F191; Integer) { }
        field(192; F192; Integer) { }
        field(193; F193; Integer) { }
        field(194; F194; Integer) { }
        field(195; F195; Integer) { }
        field(196; F196; Integer) { }
        field(197; F197; Integer) { }
        field(198; F198; Integer) { }
        field(199; F199; Integer) { }
        field(200; F200; Integer) { }
        field(201; F201; Integer) { }
        field(202; F202; Integer) { }
        field(203; F203; Integer) { }
        field(204; F204; Integer) { }
        field(205; F205; Integer) { }
        field(206; F206; Integer) { }
        field(207; F207; Integer) { }
        field(208; F208; Integer) { }
        field(209; F209; Integer) { }
        field(210; F210; Integer) { }
        field(211; F211; Integer) { }
        field(212; F212; Integer) { }
        field(213; F213; Integer) { }
        field(214; F214; Integer) { }
        field(215; F215; Integer) { }
        field(216; F216; Integer) { }
        field(217; F217; Integer) { }
        field(218; F218; Integer) { }
        field(219; F219; Integer) { }
        field(220; F220; Integer) { }
        field(221; F221; Integer) { }
        field(222; F222; Integer) { }
        field(223; F223; Integer) { }
        field(224; F224; Integer) { }
        field(225; F225; Integer) { }
        field(226; F226; Integer) { }
        field(227; F227; Integer) { }
        field(228; F228; Integer) { }
        field(229; F229; Integer) { }
        field(230; F230; Integer) { }
        field(231; F231; Integer) { }
        field(232; F232; Integer) { }
        field(233; F233; Integer) { }
        field(234; F234; Integer) { }
        field(235; F235; Integer) { }
        field(236; F236; Integer) { }
        field(237; F237; Integer) { }
        field(238; F238; Integer) { }
        field(239; F239; Integer) { }
        field(240; F240; Integer) { }
        field(241; F241; Integer) { }
        field(242; F242; Integer) { }
        field(243; F243; Integer) { }
        field(244; F244; Integer) { }
        field(245; F245; Integer) { }
        field(246; F246; Integer) { }
        field(247; F247; Integer) { }
        field(248; F248; Integer) { }
        field(249; F249; Integer) { }
        field(250; F250; Integer) { }
        field(251; F251; Integer) { }
        field(252; F252; Integer) { }
        field(253; F253; Integer) { }
        field(254; F254; Integer) { }
        field(255; F255; Integer) { }
        field(256; F256; Integer) { }
        field(257; F257; Integer) { }
        field(258; F258; Integer) { }
        field(259; F259; Integer) { }
        field(260; F260; Integer) { }
        field(261; F261; Integer) { }
        field(262; F262; Integer) { }
        field(263; F263; Integer) { }
        field(264; F264; Integer) { }
        field(265; F265; Integer) { }
        field(266; F266; Integer) { }
        field(267; F267; Integer) { }
        field(268; F268; Integer) { }
        field(269; F269; Integer) { }
        field(270; F270; Integer) { }
        field(271; F271; Integer) { }
        field(272; F272; Integer) { }
        field(273; F273; Integer) { }
        field(274; F274; Integer) { }
        field(275; F275; Integer) { }
        field(276; F276; Integer) { }
        field(277; F277; Integer) { }
        field(278; F278; Integer) { }
        field(279; F279; Integer) { }
        field(280; F280; Integer) { }
        field(281; F281; Integer) { }
        field(282; F282; Integer) { }
        field(283; F283; Integer) { }
        field(284; F284; Integer) { }
        field(285; F285; Integer) { }
        field(286; F286; Integer) { }
        field(287; F287; Integer) { }
        field(288; F288; Integer) { }
        field(289; F289; Integer) { }
        field(290; F290; Integer) { }
        field(291; F291; Integer) { }
        field(292; F292; Integer) { }
        field(293; F293; Integer) { }
        field(294; F294; Integer) { }
        field(295; F295; Integer) { }
        field(296; F296; Integer) { }
        field(297; F297; Integer) { }
        field(298; F298; Integer) { }
        field(299; F299; Integer) { }
        field(300; F300; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80127 "RVM Sweep Text30 060"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Text[30]) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Text[30]) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Text[30]) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Text[30]) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Text[30]) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Text[30]) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Text[30]) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Text[30]) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Text[30]) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Text[30]) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Text[30]) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Text[30]) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Text[30]) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Text[30]) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Text[30]) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Text[30]) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Text[30]) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Text[30]) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Text[30]) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Text[30]) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Text[30]) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Text[30]) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Text[30]) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Text[30]) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Text[30]) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Text[30]) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Text[30]) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Text[30]) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Text[30]) { }
        field(60; F060; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80128 "RVM Sweep Text250 060"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[250]) { }
        field(3; F003; Text[250]) { }
        field(4; F004; Text[250]) { }
        field(5; F005; Text[250]) { }
        field(6; F006; Text[250]) { }
        field(7; F007; Text[250]) { }
        field(8; F008; Text[250]) { }
        field(9; F009; Text[250]) { }
        field(10; F010; Text[250]) { }
        field(11; F011; Text[250]) { }
        field(12; F012; Text[250]) { }
        field(13; F013; Text[250]) { }
        field(14; F014; Text[250]) { }
        field(15; F015; Text[250]) { }
        field(16; F016; Text[250]) { }
        field(17; F017; Text[250]) { }
        field(18; F018; Text[250]) { }
        field(19; F019; Text[250]) { }
        field(20; F020; Text[250]) { }
        field(21; F021; Text[250]) { }
        field(22; F022; Text[250]) { }
        field(23; F023; Text[250]) { }
        field(24; F024; Text[250]) { }
        field(25; F025; Text[250]) { }
        field(26; F026; Text[250]) { }
        field(27; F027; Text[250]) { }
        field(28; F028; Text[250]) { }
        field(29; F029; Text[250]) { }
        field(30; F030; Text[250]) { }
        field(31; F031; Text[250]) { }
        field(32; F032; Text[250]) { }
        field(33; F033; Text[250]) { }
        field(34; F034; Text[250]) { }
        field(35; F035; Text[250]) { }
        field(36; F036; Text[250]) { }
        field(37; F037; Text[250]) { }
        field(38; F038; Text[250]) { }
        field(39; F039; Text[250]) { }
        field(40; F040; Text[250]) { }
        field(41; F041; Text[250]) { }
        field(42; F042; Text[250]) { }
        field(43; F043; Text[250]) { }
        field(44; F044; Text[250]) { }
        field(45; F045; Text[250]) { }
        field(46; F046; Text[250]) { }
        field(47; F047; Text[250]) { }
        field(48; F048; Text[250]) { }
        field(49; F049; Text[250]) { }
        field(50; F050; Text[250]) { }
        field(51; F051; Text[250]) { }
        field(52; F052; Text[250]) { }
        field(53; F053; Text[250]) { }
        field(54; F054; Text[250]) { }
        field(55; F055; Text[250]) { }
        field(56; F056; Text[250]) { }
        field(57; F057; Text[250]) { }
        field(58; F058; Text[250]) { }
        field(59; F059; Text[250]) { }
        field(60; F060; Text[250]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80151 "RVM Sweep Mixed 041"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80152 "RVM Sweep Mixed 042"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80153 "RVM Sweep Mixed 043"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80154 "RVM Sweep Mixed 044"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80155 "RVM Sweep Mixed 045"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80156 "RVM Sweep Mixed 046"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80157 "RVM Sweep Mixed 047"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80158 "RVM Sweep Mixed 048"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80159 "RVM Sweep Mixed 049"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80160 "RVM Sweep Mixed 061"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80161 "RVM Sweep Mixed 091"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80162 "RVM Sweep Mixed 092"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80163 "RVM Sweep Mixed 093"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80164 "RVM Sweep Mixed 094"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80165 "RVM Sweep Mixed 095"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80166 "RVM Sweep Mixed 096"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80167 "RVM Sweep Mixed 097"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80168 "RVM Sweep Mixed 098"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80169 "RVM Sweep Mixed 099"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80170 "RVM Sweep Mixed 181"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80171 "RVM Sweep Mixed 182"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80172 "RVM Sweep Mixed 183"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80173 "RVM Sweep Mixed 184"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80174 "RVM Sweep Mixed 185"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80175 "RVM Sweep Mixed 186"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80176 "RVM Sweep Mixed 187"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80177 "RVM Sweep Mixed 188"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80178 "RVM Sweep Mixed 189"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80179 "RVM Sweep Mixed 190"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80180 "RVM Sweep Mixed 191"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80181 "RVM Sweep Mixed 192"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80182 "RVM Sweep Mixed 193"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80183 "RVM Sweep Mixed 194"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80184 "RVM Sweep Mixed 195"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80185 "RVM Sweep Mixed 196"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80186 "RVM Sweep Mixed 197"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
        field(197; F197; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80187 "RVM Sweep Mixed 198"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
        field(197; F197; Integer) { }
        field(198; F198; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80188 "RVM Sweep Mixed 199"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { }
        field(32; F032; Text[30]) { }
        field(33; F033; Integer) { }
        field(34; F034; Text[30]) { }
        field(35; F035; Integer) { }
        field(36; F036; Text[30]) { }
        field(37; F037; Integer) { }
        field(38; F038; Text[30]) { }
        field(39; F039; Integer) { }
        field(40; F040; Text[30]) { }
        field(41; F041; Integer) { }
        field(42; F042; Text[30]) { }
        field(43; F043; Integer) { }
        field(44; F044; Text[30]) { }
        field(45; F045; Integer) { }
        field(46; F046; Text[30]) { }
        field(47; F047; Integer) { }
        field(48; F048; Text[30]) { }
        field(49; F049; Integer) { }
        field(50; F050; Text[30]) { }
        field(51; F051; Integer) { }
        field(52; F052; Text[30]) { }
        field(53; F053; Integer) { }
        field(54; F054; Text[30]) { }
        field(55; F055; Integer) { }
        field(56; F056; Text[30]) { }
        field(57; F057; Integer) { }
        field(58; F058; Text[30]) { }
        field(59; F059; Integer) { }
        field(60; F060; Text[30]) { }
        field(61; F061; Integer) { }
        field(62; F062; Text[30]) { }
        field(63; F063; Integer) { }
        field(64; F064; Text[30]) { }
        field(65; F065; Integer) { }
        field(66; F066; Text[30]) { }
        field(67; F067; Integer) { }
        field(68; F068; Text[30]) { }
        field(69; F069; Integer) { }
        field(70; F070; Text[30]) { }
        field(71; F071; Integer) { }
        field(72; F072; Text[30]) { }
        field(73; F073; Integer) { }
        field(74; F074; Text[30]) { }
        field(75; F075; Integer) { }
        field(76; F076; Text[30]) { }
        field(77; F077; Integer) { }
        field(78; F078; Text[30]) { }
        field(79; F079; Integer) { }
        field(80; F080; Text[30]) { }
        field(81; F081; Integer) { }
        field(82; F082; Text[30]) { }
        field(83; F083; Integer) { }
        field(84; F084; Text[30]) { }
        field(85; F085; Integer) { }
        field(86; F086; Text[30]) { }
        field(87; F087; Integer) { }
        field(88; F088; Text[30]) { }
        field(89; F089; Integer) { }
        field(90; F090; Text[30]) { }
        field(91; F091; Integer) { }
        field(92; F092; Text[30]) { }
        field(93; F093; Integer) { }
        field(94; F094; Text[30]) { }
        field(95; F095; Integer) { }
        field(96; F096; Text[30]) { }
        field(97; F097; Integer) { }
        field(98; F098; Text[30]) { }
        field(99; F099; Integer) { }
        field(100; F100; Text[30]) { }
        field(101; F101; Integer) { }
        field(102; F102; Text[30]) { }
        field(103; F103; Integer) { }
        field(104; F104; Text[30]) { }
        field(105; F105; Integer) { }
        field(106; F106; Text[30]) { }
        field(107; F107; Integer) { }
        field(108; F108; Text[30]) { }
        field(109; F109; Integer) { }
        field(110; F110; Text[30]) { }
        field(111; F111; Integer) { }
        field(112; F112; Text[30]) { }
        field(113; F113; Integer) { }
        field(114; F114; Text[30]) { }
        field(115; F115; Integer) { }
        field(116; F116; Text[30]) { }
        field(117; F117; Integer) { }
        field(118; F118; Text[30]) { }
        field(119; F119; Integer) { }
        field(120; F120; Text[30]) { }
        field(121; F121; Integer) { }
        field(122; F122; Text[30]) { }
        field(123; F123; Integer) { }
        field(124; F124; Text[30]) { }
        field(125; F125; Integer) { }
        field(126; F126; Text[30]) { }
        field(127; F127; Integer) { }
        field(128; F128; Text[30]) { }
        field(129; F129; Integer) { }
        field(130; F130; Text[30]) { }
        field(131; F131; Integer) { }
        field(132; F132; Text[30]) { }
        field(133; F133; Integer) { }
        field(134; F134; Text[30]) { }
        field(135; F135; Integer) { }
        field(136; F136; Text[30]) { }
        field(137; F137; Integer) { }
        field(138; F138; Text[30]) { }
        field(139; F139; Integer) { }
        field(140; F140; Text[30]) { }
        field(141; F141; Integer) { }
        field(142; F142; Text[30]) { }
        field(143; F143; Integer) { }
        field(144; F144; Text[30]) { }
        field(145; F145; Integer) { }
        field(146; F146; Text[30]) { }
        field(147; F147; Integer) { }
        field(148; F148; Text[30]) { }
        field(149; F149; Integer) { }
        field(150; F150; Text[30]) { }
        field(151; F151; Integer) { }
        field(152; F152; Text[30]) { }
        field(153; F153; Integer) { }
        field(154; F154; Text[30]) { }
        field(155; F155; Integer) { }
        field(156; F156; Text[30]) { }
        field(157; F157; Integer) { }
        field(158; F158; Text[30]) { }
        field(159; F159; Integer) { }
        field(160; F160; Text[30]) { }
        field(161; F161; Integer) { }
        field(162; F162; Text[30]) { }
        field(163; F163; Integer) { }
        field(164; F164; Text[30]) { }
        field(165; F165; Integer) { }
        field(166; F166; Text[30]) { }
        field(167; F167; Integer) { }
        field(168; F168; Text[30]) { }
        field(169; F169; Integer) { }
        field(170; F170; Text[30]) { }
        field(171; F171; Integer) { }
        field(172; F172; Text[30]) { }
        field(173; F173; Integer) { }
        field(174; F174; Text[30]) { }
        field(175; F175; Integer) { }
        field(176; F176; Text[30]) { }
        field(177; F177; Integer) { }
        field(178; F178; Text[30]) { }
        field(179; F179; Integer) { }
        field(180; F180; Text[30]) { }
        field(181; F181; Integer) { }
        field(182; F182; Text[30]) { }
        field(183; F183; Integer) { }
        field(184; F184; Text[30]) { }
        field(185; F185; Integer) { }
        field(186; F186; Text[30]) { }
        field(187; F187; Integer) { }
        field(188; F188; Text[30]) { }
        field(189; F189; Integer) { }
        field(190; F190; Text[30]) { }
        field(191; F191; Integer) { }
        field(192; F192; Text[30]) { }
        field(193; F193; Integer) { }
        field(194; F194; Text[30]) { }
        field(195; F195; Integer) { }
        field(196; F196; Text[30]) { }
        field(197; F197; Integer) { }
        field(198; F198; Text[30]) { }
        field(199; F199; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80190 "RVM Sweep Flow 30 30"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(32; F032; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(33; F033; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(34; F034; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(35; F035; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(36; F036; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(37; F037; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(38; F038; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(39; F039; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(40; F040; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(41; F041; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(42; F042; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(43; F043; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(44; F044; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(45; F045; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(46; F046; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(47; F047; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(48; F048; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(49; F049; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(50; F050; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(51; F051; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(52; F052; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(53; F053; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(54; F054; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(55; F055; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(56; F056; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(57; F057; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(58; F058; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(59; F059; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(60; F060; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80191 "RVM Sweep Flow 30 40"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(32; F032; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(33; F033; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(34; F034; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(35; F035; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(36; F036; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(37; F037; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(38; F038; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(39; F039; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(40; F040; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(41; F041; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(42; F042; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(43; F043; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(44; F044; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(45; F045; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(46; F046; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(47; F047; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(48; F048; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(49; F049; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(50; F050; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(51; F051; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(52; F052; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(53; F053; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(54; F054; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(55; F055; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(56; F056; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(57; F057; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(58; F058; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(59; F059; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(60; F060; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(61; F061; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(62; F062; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(63; F063; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(64; F064; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(65; F065; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(66; F066; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(67; F067; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(68; F068; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(69; F069; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
        field(70; F070; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80192 "RVM Sweep Disabled"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
        field(31; F031; Integer) { Enabled = false; }
        field(32; F032; Integer) { Enabled = false; }
        field(33; F033; Integer) { Enabled = false; }
        field(34; F034; Integer) { Enabled = false; }
        field(35; F035; Integer) { Enabled = false; }
        field(36; F036; Integer) { Enabled = false; }
        field(37; F037; Integer) { Enabled = false; }
        field(38; F038; Integer) { Enabled = false; }
        field(39; F039; Integer) { Enabled = false; }
        field(40; F040; Integer) { Enabled = false; }
        field(41; F041; Integer) { Enabled = false; }
        field(42; F042; Integer) { Enabled = false; }
        field(43; F043; Integer) { Enabled = false; }
        field(44; F044; Integer) { Enabled = false; }
        field(45; F045; Integer) { Enabled = false; }
        field(46; F046; Integer) { Enabled = false; }
        field(47; F047; Integer) { Enabled = false; }
        field(48; F048; Integer) { Enabled = false; }
        field(49; F049; Integer) { Enabled = false; }
        field(50; F050; Integer) { Enabled = false; }
        field(51; F051; Integer) { Enabled = false; }
        field(52; F052; Integer) { Enabled = false; }
        field(53; F053; Integer) { Enabled = false; }
        field(54; F054; Integer) { Enabled = false; }
        field(55; F055; Integer) { Enabled = false; }
        field(56; F056; Integer) { Enabled = false; }
        field(57; F057; Integer) { Enabled = false; }
        field(58; F058; Integer) { Enabled = false; }
        field(59; F059; Integer) { Enabled = false; }
        field(60; F060; Integer) { Enabled = false; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80193 "RVM Sweep Ext 30"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
        field(21; F021; Integer) { }
        field(22; F022; Text[30]) { }
        field(23; F023; Integer) { }
        field(24; F024; Text[30]) { }
        field(25; F025; Integer) { }
        field(26; F026; Text[30]) { }
        field(27; F027; Integer) { }
        field(28; F028; Text[30]) { }
        field(29; F029; Integer) { }
        field(30; F030; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80197 "RVM Sweep Ext3 20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F002; Text[30]) { }
        field(3; F003; Integer) { }
        field(4; F004; Text[30]) { }
        field(5; F005; Integer) { }
        field(6; F006; Text[30]) { }
        field(7; F007; Integer) { }
        field(8; F008; Text[30]) { }
        field(9; F009; Integer) { }
        field(10; F010; Text[30]) { }
        field(11; F011; Integer) { }
        field(12; F012; Text[30]) { }
        field(13; F013; Integer) { }
        field(14; F014; Text[30]) { }
        field(15; F015; Integer) { }
        field(16; F016; Text[30]) { }
        field(17; F017; Integer) { }
        field(18; F018; Text[30]) { }
        field(19; F019; Integer) { }
        field(20; F020; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 80194 "RVM Sweep Ext 30 A" extends "RVM Sweep Ext 30"
{
    fields
    {
        field(80201; E001; Integer) { }
        field(80202; E002; Text[30]) { }
        field(80203; E003; Integer) { }
        field(80204; E004; Text[30]) { }
        field(80205; E005; Integer) { }
        field(80206; E006; Text[30]) { }
        field(80207; E007; Integer) { }
        field(80208; E008; Text[30]) { }
        field(80209; E009; Integer) { }
        field(80210; E010; Text[30]) { }
        field(80211; E011; Integer) { }
        field(80212; E012; Text[30]) { }
        field(80213; E013; Integer) { }
        field(80214; E014; Text[30]) { }
        field(80215; E015; Integer) { }
        field(80216; E016; Text[30]) { }
        field(80217; E017; Integer) { }
        field(80218; E018; Text[30]) { }
        field(80219; E019; Integer) { }
        field(80220; E020; Text[30]) { }
        field(80221; E021; Integer) { }
        field(80222; E022; Text[30]) { }
        field(80223; E023; Integer) { }
        field(80224; E024; Text[30]) { }
        field(80225; E025; Integer) { }
        field(80226; E026; Text[30]) { }
        field(80227; E027; Integer) { }
        field(80228; E028; Text[30]) { }
        field(80229; E029; Integer) { }
        field(80230; E030; Text[30]) { }
    }
}

tableextension 80198 "RVM Sweep Ext3 20 1" extends "RVM Sweep Ext3 20"
{
    fields
    {
        field(80301; E101; Integer) { }
        field(80302; E102; Integer) { }
        field(80303; E103; Integer) { }
        field(80304; E104; Integer) { }
        field(80305; E105; Integer) { }
        field(80306; E106; Integer) { }
        field(80307; E107; Integer) { }
        field(80308; E108; Integer) { }
        field(80309; E109; Integer) { }
        field(80310; E110; Integer) { }
        field(80311; E111; Integer) { }
        field(80312; E112; Integer) { }
        field(80313; E113; Integer) { }
        field(80314; E114; Integer) { }
        field(80315; E115; Integer) { }
        field(80316; E116; Integer) { }
        field(80317; E117; Integer) { }
        field(80318; E118; Integer) { }
        field(80319; E119; Integer) { }
        field(80320; E120; Integer) { }
    }
}

tableextension 80199 "RVM Sweep Ext3 20 2" extends "RVM Sweep Ext3 20"
{
    fields
    {
        field(80401; E201; Integer) { }
        field(80402; E202; Integer) { }
        field(80403; E203; Integer) { }
        field(80404; E204; Integer) { }
        field(80405; E205; Integer) { }
        field(80406; E206; Integer) { }
        field(80407; E207; Integer) { }
        field(80408; E208; Integer) { }
        field(80409; E209; Integer) { }
        field(80410; E210; Integer) { }
        field(80411; E211; Integer) { }
        field(80412; E212; Integer) { }
        field(80413; E213; Integer) { }
        field(80414; E214; Integer) { }
        field(80415; E215; Integer) { }
        field(80416; E216; Integer) { }
        field(80417; E217; Integer) { }
        field(80418; E218; Integer) { }
        field(80419; E219; Integer) { }
        field(80420; E220; Integer) { }
    }
}

tableextension 80195 "RVM Sweep Ext3 20 3" extends "RVM Sweep Ext3 20"
{
    fields
    {
        field(80501; E301; Integer) { }
        field(80502; E302; Integer) { }
        field(80503; E303; Integer) { }
        field(80504; E304; Integer) { }
        field(80505; E305; Integer) { }
        field(80506; E306; Integer) { }
        field(80507; E307; Integer) { }
        field(80508; E308; Integer) { }
        field(80509; E309; Integer) { }
        field(80510; E310; Integer) { }
        field(80511; E311; Integer) { }
        field(80512; E312; Integer) { }
        field(80513; E313; Integer) { }
        field(80514; E314; Integer) { }
        field(80515; E315; Integer) { }
        field(80516; E316; Integer) { }
        field(80517; E317; Integer) { }
        field(80518; E318; Integer) { }
        field(80519; E319; Integer) { }
        field(80520; E320; Integer) { }
    }
}

table 80548 "RVM Control"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80549 "RVM Key Rv"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RvKey; SystemRowVersion) { }
    }
}

table 80550 "RVM Ext Key Base"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 80551 "RVM Ext Key" extends "RVM Ext Key Base"
{
    keys
    {
        key(RvKey; SystemRowVersion) { }
    }
}

table 80552 "RVM Key Stamp"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
        field(4; Stamp; BigInteger) { SQLTimestamp = true; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80553 "RVM Sift"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(SiftKey; Name) { SumIndexFields = Amount; }
    }
}

table 80554 "RVM On Insert Body"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Amount := Id;
    end;
}

table 80555 "RVM On Insert Empty"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
    end;
}

table 80556 "RVM Subscribed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80560 "RVM Db Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80561 "RVM Db Trigger 2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80563 "RVM Db Trigger 3"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80562 "RVM Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Row: Record "RVM Control";
            begin
                Row.Init();
                Row.Id := Id;
                Row.Insert();
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80570 "RVM Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Probe Id"; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80568 "RVM Probe"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
        field(4; ChildCount; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 80569 "RVM Probe Keyed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
        field(4; ChildCount; Integer) { FieldClass = FlowField; CalcFormula = count("RVM Child"); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RvKey; SystemRowVersion) { }
    }
}

codeunit 80557 "RVM Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"RVM Subscribed", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBefore(var Rec: Record "RVM Subscribed")
    begin
        Rec.Name := 'before';
    end;

    [EventSubscriber(ObjectType::Table, Database::"RVM Subscribed", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfter(var Rec: Record "RVM Subscribed")
    begin
    end;
}

codeunit 80559 "RVM Db Trigger Subs"
{
    EventSubscriberInstance = Manual;

    var
        Inserts: Integer;

    procedure Calls(): Integer
    begin
        exit(Inserts);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId in [Database::"RVM Db Trigger", Database::"RVM Db Trigger 2", Database::"RVM Db Trigger 3"] then
            OnDatabaseInsert := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnInsertDb(RecRef: RecordRef)
    begin
        if RecRef.Number in [Database::"RVM Db Trigger", Database::"RVM Db Trigger 2", Database::"RVM Db Trigger 3"] then
            Inserts += 1;
    end;
}

codeunit 80538 "RVM Steps"
{
    var
        Mark: BigInteger;

    procedure Clean(TableNo: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableNo);
        RecRef.DeleteAll();
        Commit();
    end;

    // One Insert of the row with this Id into the table, as the mode says: plain = Insert(), true = Insert(true), sysid = Insert(false, true),
    // recref and recref-true = the same through a RecordRef, media = Insert() after a stream was imported into the Media or MediaSet field,
    // validate = Validate of a field whose OnValidate trigger inserts into "RVM Control".
    local procedure InsertRow(TableNo: Integer; Id: Integer; Mode: Text)
    var
        RecRef: RecordRef;
        Source: Record "RVM Source";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        R80426: Record "RVM Narrow";
        R80427: Record "RVM Wide60";
        R80428: Record "RVM Wide300";
        R80429: Record "RVM Long";
        R80430: Record "RVM Ext Base 1";
        R80432: Record "RVM Ext Base 3";
        R80436: Record "RVM MediaSet";
        R80437: Record "RVM Media";
        R80438: Record "RVM No Company";
        R80450: Record "RVM Control";
        R80451: Record "RVM Key Rv";
        R80452: Record "RVM Ext Key Base";
        R80454: Record "RVM Key Stamp";
        R80455: Record "RVM Sift";
        R80456: Record "RVM On Insert Body";
        R80457: Record "RVM On Insert Empty";
        R80458: Record "RVM Subscribed";
        R80462: Record "RVM Db Trigger";
        R80463: Record "RVM Db Trigger 2";
        R80465: Record "RVM Db Trigger 3";
    begin
        case Mode of
            'recref', 'recref-true':
                begin
                    RecRef.Open(TableNo);
                    RecRef.Init();
                    RecRef.Field(1).Value := Id;
                    RecRef.Insert(Mode = 'recref-true');
                    exit;
                end;
            'validate':
                begin
                    Source.Init();
                    Source.Id := Id;
                    Source.Validate(Name, 'x');
                    exit;
                end;
        end;
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('x');
        TempBlob.CreateInStream(InS);
        case TableNo of
            80524:
                begin
                    R80426.Init();
                    R80426.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80426.Insert();
                        'true':
                            R80426.Insert(true);
                        'sysid':
                            R80426.Insert(false, true);
                    end;
                end;
            80525:
                begin
                    R80427.Init();
                    R80427.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80427.Insert();
                        'true':
                            R80427.Insert(true);
                        'sysid':
                            R80427.Insert(false, true);
                    end;
                end;
            80526:
                begin
                    R80428.Init();
                    R80428.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80428.Insert();
                        'true':
                            R80428.Insert(true);
                        'sysid':
                            R80428.Insert(false, true);
                    end;
                end;
            80527:
                begin
                    R80429.Init();
                    R80429.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80429.Insert();
                        'true':
                            R80429.Insert(true);
                        'sysid':
                            R80429.Insert(false, true);
                    end;
                end;
            80528:
                begin
                    R80430.Init();
                    R80430.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80430.Insert();
                        'true':
                            R80430.Insert(true);
                        'sysid':
                            R80430.Insert(false, true);
                    end;
                end;
            80530:
                begin
                    R80432.Init();
                    R80432.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80432.Insert();
                        'true':
                            R80432.Insert(true);
                        'sysid':
                            R80432.Insert(false, true);
                    end;
                end;
            80534:
                begin
                    R80436.Init();
                    R80436.Id := Id;
                    if Mode = 'media' then
                        R80436.Pic.ImportStream(InS, 'x');
                    case Mode of
                        'plain', 'media':
                            R80436.Insert();
                        'true':
                            R80436.Insert(true);
                        'sysid':
                            R80436.Insert(false, true);
                    end;
                end;
            80535:
                begin
                    R80437.Init();
                    R80437.Id := Id;
                    if Mode = 'media' then
                        R80437.Pic.ImportStream(InS, 'x');
                    case Mode of
                        'plain', 'media':
                            R80437.Insert();
                        'true':
                            R80437.Insert(true);
                        'sysid':
                            R80437.Insert(false, true);
                    end;
                end;
            80536:
                begin
                    R80438.Init();
                    R80438.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80438.Insert();
                        'true':
                            R80438.Insert(true);
                        'sysid':
                            R80438.Insert(false, true);
                    end;
                end;
            80548:
                begin
                    R80450.Init();
                    R80450.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80450.Insert();
                        'true':
                            R80450.Insert(true);
                        'sysid':
                            R80450.Insert(false, true);
                    end;
                end;
            80549:
                begin
                    R80451.Init();
                    R80451.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80451.Insert();
                        'true':
                            R80451.Insert(true);
                        'sysid':
                            R80451.Insert(false, true);
                    end;
                end;
            80550:
                begin
                    R80452.Init();
                    R80452.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80452.Insert();
                        'true':
                            R80452.Insert(true);
                        'sysid':
                            R80452.Insert(false, true);
                    end;
                end;
            80552:
                begin
                    R80454.Init();
                    R80454.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80454.Insert();
                        'true':
                            R80454.Insert(true);
                        'sysid':
                            R80454.Insert(false, true);
                    end;
                end;
            80553:
                begin
                    R80455.Init();
                    R80455.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80455.Insert();
                        'true':
                            R80455.Insert(true);
                        'sysid':
                            R80455.Insert(false, true);
                    end;
                end;
            80554:
                begin
                    R80456.Init();
                    R80456.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80456.Insert();
                        'true':
                            R80456.Insert(true);
                        'sysid':
                            R80456.Insert(false, true);
                    end;
                end;
            80555:
                begin
                    R80457.Init();
                    R80457.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80457.Insert();
                        'true':
                            R80457.Insert(true);
                        'sysid':
                            R80457.Insert(false, true);
                    end;
                end;
            80556:
                begin
                    R80458.Init();
                    R80458.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80458.Insert();
                        'true':
                            R80458.Insert(true);
                        'sysid':
                            R80458.Insert(false, true);
                    end;
                end;
            80560:
                begin
                    R80462.Init();
                    R80462.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80462.Insert();
                        'true':
                            R80462.Insert(true);
                        'sysid':
                            R80462.Insert(false, true);
                    end;
                end;
            80561:
                begin
                    R80463.Init();
                    R80463.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80463.Insert();
                        'true':
                            R80463.Insert(true);
                        'sysid':
                            R80463.Insert(false, true);
                    end;
                end;
            80563:
                begin
                    R80465.Init();
                    R80465.Id := Id;
                    case Mode of
                        'plain', 'media':
                            R80465.Insert();
                        'true':
                            R80465.Insert(true);
                        'sysid':
                            R80465.Insert(false, true);
                    end;
                end;
        end;
    end;

    local procedure Commonest(Values: List of [Integer]): Integer
    var
        Counts: Dictionary of [Integer, Integer];
        Value: Integer;
        Best: Integer;
        BestCount: Integer;
    begin
        foreach Value in Values do
            if Counts.ContainsKey(Value) then
                Counts.Set(Value, Counts.Get(Value) + 1)
            else
                Counts.Add(Value, 1);
        foreach Value in Counts.Keys() do
            if Counts.Get(Value) > BestCount then begin
                Best := Value;
                BestCount := Counts.Get(Value);
            end;
        exit(Best);
    end;

    local procedure Phase(var Observer: Codeunit "Probe Observer"; Label: Text; TableNo: Integer; Mode: Text; Count: Integer; Offset: Integer)
    var
        Prev: BigInteger;
        Cur: BigInteger;
        Rises: Text;
        Sizes: List of [Integer];
        Gaps: List of [Integer];
        LastAt: Integer;
        FirstAt: Integer;
        I: Integer;
    begin
        Prev := LastUsedRowVersion();
        for I := 1 to Count do begin
            InsertRow(TableNo, Offset + I, Mode);
            Cur := LastUsedRowVersion();
            if Cur <> Prev then begin
                Rises += StrSubstNo('%1:+%2 ', I, Format(Cur - Prev, 0, 9));
                Sizes.Add(Cur - Prev);
                if FirstAt = 0 then
                    FirstAt := I
                else
                    Gaps.Add(I - LastAt);
                LastAt := I;
            end;
            Prev := Cur;
        end;
        if Rises = '' then
            Rises := 'none';
        if Count <= 12 then
            Observer.Observe(Label + '-rises', Rises.Trim())
        else begin
            // Many Inserts: the first Insert that raises the version, and the commonest rise and the commonest distance between two rises
            // (another session's write can add one to a rise or add a rise).
            Observer.Observe(Label + '-first', Format(FirstAt));
            Observer.Observe(Label + '-size', Format(Commonest(Sizes)));
            Observer.Observe(Label + '-gap', Format(Commonest(Gaps)));
        end;
        Commit();
        Cur := LastUsedRowVersion();
        Observer.Observe(Label + '-commit', Format(Cur - Prev, 0, 9));
    end;

    // Sweep cell: 60 Inserts through a RecordRef into an empty table, where the version rises.
    procedure RunSweep(var Observer: Codeunit "Probe Observer"; TableNo: Integer)
    begin
        Clean(TableNo);
        Phase(Observer, 'sweep', TableNo, 'recref', 60, 0);
        Clean(TableNo);
    end;

    // The first row of the table after the Commit: its Name and Amount (what a trigger or a subscriber set).
    local procedure ObserveFirst(var Observer: Codeunit "Probe Observer"; TableNo: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableNo);
        RecRef.FindFirst();
        Observer.Observe('first-name', Format(RecRef.Field(2).Value));
        Observer.Observe('first-amount', Format(RecRef.Field(3).Value));
    end;

    // Cell of the buffer size and of the switches: Count Inserts into an empty table, then Count more into the table that holds the first
    // Count committed rows. Observes where LastUsedRowVersion() rises (Insert number:+rise) and by how much the Commit() raises it.
    // ObserveRow: also the Name and Amount of the first row.
    procedure Run(var Observer: Codeunit "Probe Observer"; TableNo: Integer; CleanNo: Integer; Mode: Text; Count: Integer; ObserveRow: Boolean)
    var
        DbSubs: Codeunit "RVM Db Trigger Subs";
        InsertMode: Text;
    begin
        InsertMode := Mode;
        if Mode.StartsWith('dbtrig-') then begin
            BindSubscription(DbSubs);
            InsertMode := CopyStr(Mode, 8);
        end;
        Clean(CleanNo);
        Phase(Observer, 'empty', TableNo, InsertMode, Count, 0);
        if ObserveRow then
            ObserveFirst(Observer, CleanNo);
        Phase(Observer, 'held', TableNo, InsertMode, Count, Count);
        if Mode.StartsWith('dbtrig-') then begin
            Observer.Observe('db-trigger-calls', Format(DbSubs.Calls()));
            UnbindSubscription(DbSubs);
        end;
        Clean(CleanNo);
    end;

    // The index of the key whose first field is FieldNo.
    local procedure KeyOf(var R: RecordRef; FieldNo: Integer): Integer
    var
        I: Integer;
    begin
        for I := 1 to R.KeyCount() do
            if R.KeyIndex(I).FieldIndex(1).Number = FieldNo then
                exit(I);
    end;


    // Cell of the senders matrix on a Record: the statement Stmt after K waiting Inserts of "RVM Probe" (Ids 1 to K) next to the two
    // committed rows 1000 and 1001. Observes by how much LastUsedRowVersion() rises at the statement. Iso is the ReadIsolation of the
    // Record, Flt the filter or key set before the statement.
    procedure RecCellP(var Observer: Codeunit "Probe Observer"; Iso: Text; Stmt: Text; Flt: Text; K: Integer)
    var
        R: Record "RVM Probe";
        W: Record "RVM Probe";
        Before: BigInteger;
        After: BigInteger;
        Found: Boolean;
        Cnt: Integer;
        I: Integer;
    begin
        PrepareP();
        case Iso of
            'ReadCommitted':
                R.ReadIsolation := IsolationLevel::ReadCommitted;
            'ReadUncommitted':
                R.ReadIsolation := IsolationLevel::ReadUncommitted;
            'UpdLock':
                R.ReadIsolation := IsolationLevel::UpdLock;
            'RepeatableRead':
                R.ReadIsolation := IsolationLevel::RepeatableRead;
        end;
        case Flt of
            'rvfilter':
                R.SetFilter(SystemRowVersion, '>%1', Mark);
            'rvkey':
                begin
                    R.SetCurrentKey(SystemRowVersion);
                    R.SetFilter(SystemRowVersion, '>%1', Mark);
                end;
            'namekey':
                R.SetCurrentKey(Name);
        end;
        case Stmt of
            'NextAfterFirst':
                Found := R.FindFirst();
            'NextAfterLast':
                Found := R.FindLast();
            'NextAfterSet':
                Found := R.FindSet();
            'CalcFields':
                R.Get(1000);
            'MarkedFind', 'MarkedCount':
                begin
                    R.Get(1000);
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
        end;
        for I := 1 to K do begin
            W.Init();
            W.Id := I;
            W.Insert();
        end;
        Before := LastUsedRowVersion();
        case Stmt of
            'Get':
                R.Get(1000);
            'FindFirst', 'MarkedFind':
                Found := R.FindFirst();
            'FindSet':
                Found := R.FindSet();
            'FindSetTrue':
                Found := R.FindSet(true);
            'FindLast':
                Found := R.FindLast();
            'NextAfterFirst', 'NextAfterLast', 'NextAfterSet':
                Cnt := R.Next();
            'Count', 'MarkedCount':
                Cnt := R.Count();
            'IsEmpty':
                Found := R.IsEmpty();
            'CalcFields':
                R.CalcFields(ChildCount);
            'CalcSums':
                R.CalcSums(Amount);
            'AutoCalc':
                begin
                    R.SetAutoCalcFields(ChildCount);
                    Found := R.FindFirst();
                end;
            'LockFind':
                begin
                    R.LockTable();
                    Found := R.FindFirst();
                end;
        end;
        After := LastUsedRowVersion();
        Observer.Observe(StrSubstNo('%1/%2/k%3', Stmt, Flt, K), Format(After - Before, 0, 9));
    end;

    local procedure PrepareP()
    var
        W: Record "RVM Probe";
    begin
        W.DeleteAll();
        W.Init();
        W.Id := 1000;
        W.Insert();
        W.Init();
        W.Id := 1001;
        W.Insert();
        Commit();
        Mark := LastUsedRowVersion();
    end;

    // Cell of the senders matrix on a Record: the statement Stmt after K waiting Inserts of "RVM Probe Keyed" (Ids 1 to K) next to the two
    // committed rows 1000 and 1001. Observes by how much LastUsedRowVersion() rises at the statement. Iso is the ReadIsolation of the
    // Record, Flt the filter or key set before the statement.
    procedure RecCellK(var Observer: Codeunit "Probe Observer"; Iso: Text; Stmt: Text; Flt: Text; K: Integer)
    var
        R: Record "RVM Probe Keyed";
        W: Record "RVM Probe Keyed";
        Before: BigInteger;
        After: BigInteger;
        Found: Boolean;
        Cnt: Integer;
        I: Integer;
    begin
        PrepareK();
        case Iso of
            'ReadCommitted':
                R.ReadIsolation := IsolationLevel::ReadCommitted;
            'ReadUncommitted':
                R.ReadIsolation := IsolationLevel::ReadUncommitted;
            'UpdLock':
                R.ReadIsolation := IsolationLevel::UpdLock;
            'RepeatableRead':
                R.ReadIsolation := IsolationLevel::RepeatableRead;
        end;
        case Flt of
            'rvfilter':
                R.SetFilter(SystemRowVersion, '>%1', Mark);
            'rvkey':
                begin
                    R.SetCurrentKey(SystemRowVersion);
                    R.SetFilter(SystemRowVersion, '>%1', Mark);
                end;
            'namekey':
                R.SetCurrentKey(Name);
        end;
        case Stmt of
            'NextAfterFirst':
                Found := R.FindFirst();
            'NextAfterLast':
                Found := R.FindLast();
            'NextAfterSet':
                Found := R.FindSet();
            'CalcFields':
                R.Get(1000);
            'MarkedFind', 'MarkedCount':
                begin
                    R.Get(1000);
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
        end;
        for I := 1 to K do begin
            W.Init();
            W.Id := I;
            W.Insert();
        end;
        Before := LastUsedRowVersion();
        case Stmt of
            'Get':
                R.Get(1000);
            'FindFirst', 'MarkedFind':
                Found := R.FindFirst();
            'FindSet':
                Found := R.FindSet();
            'FindSetTrue':
                Found := R.FindSet(true);
            'FindLast':
                Found := R.FindLast();
            'NextAfterFirst', 'NextAfterLast', 'NextAfterSet':
                Cnt := R.Next();
            'Count', 'MarkedCount':
                Cnt := R.Count();
            'IsEmpty':
                Found := R.IsEmpty();
            'CalcFields':
                R.CalcFields(ChildCount);
            'CalcSums':
                R.CalcSums(Amount);
            'AutoCalc':
                begin
                    R.SetAutoCalcFields(ChildCount);
                    Found := R.FindFirst();
                end;
            'LockFind':
                begin
                    R.LockTable();
                    Found := R.FindFirst();
                end;
        end;
        After := LastUsedRowVersion();
        Observer.Observe(StrSubstNo('%1/%2/k%3', Stmt, Flt, K), Format(After - Before, 0, 9));
    end;

    local procedure PrepareK()
    var
        W: Record "RVM Probe Keyed";
    begin
        W.DeleteAll();
        W.Init();
        W.Id := 1000;
        W.Insert();
        W.Init();
        W.Id := 1001;
        W.Insert();
        Commit();
        Mark := LastUsedRowVersion();
    end;

    // Cell of the senders matrix on a RecordRef: as RecCellP.
    procedure RefCellP(var Observer: Codeunit "Probe Observer"; Iso: Text; Stmt: Text; Flt: Text; K: Integer)
    var
        R: RecordRef;
        W: Record "RVM Probe";
        RecId: RecordId;
        RvNo: Integer;
        Before: BigInteger;
        After: BigInteger;
        Found: Boolean;
        Cnt: Integer;
        I: Integer;
    begin
        PrepareP();
        RvNo := W.FieldNo(SystemRowVersion);
        W.Get(1000);
        RecId := W.RecordId;
        R.Open(80568);
        case Iso of
            'ReadCommitted':
                R.ReadIsolation := IsolationLevel::ReadCommitted;
            'ReadUncommitted':
                R.ReadIsolation := IsolationLevel::ReadUncommitted;
            'UpdLock':
                R.ReadIsolation := IsolationLevel::UpdLock;
            'RepeatableRead':
                R.ReadIsolation := IsolationLevel::RepeatableRead;
        end;
        case Flt of
            'rvfilter':
                R.Field(RvNo).SetFilter('>%1', Mark);
            'rvkey':
                begin
                    R.CurrentKeyIndex(KeyOf(R, RvNo));
                    R.Field(RvNo).SetFilter('>%1', Mark);
                end;
            'namekey':
                R.CurrentKeyIndex(KeyOf(R, W.FieldNo(Name)));
        end;
        case Stmt of
            'NextAfterFirst':
                Found := R.FindFirst();
            'NextAfterLast':
                Found := R.FindLast();
            'NextAfterSet':
                Found := R.FindSet();
            'CalcField':
                Found := R.FindFirst();
        end;
        for I := 1 to K do begin
            W.Init();
            W.Id := I;
            W.Insert();
        end;
        Before := LastUsedRowVersion();
        case Stmt of
            'Get':
                Found := R.Get(RecId);
            'FindFirst':
                Found := R.FindFirst();
            'FindSet':
                Found := R.FindSet();
            'FindSetTrue':
                Found := R.FindSet(true);
            'FindLast':
                Found := R.FindLast();
            'FindMinus':
                Found := R.Find('-');
            'NextAfterFirst', 'NextAfterLast', 'NextAfterSet':
                Cnt := R.Next();
            'Count':
                Cnt := R.Count();
            'IsEmpty':
                Found := R.IsEmpty();
            'CalcField':
                R.Field(W.FieldNo(ChildCount)).CalcField();
            'CalcSum':
                R.Field(W.FieldNo(Amount)).CalcSum();
            'LockFind':
                begin
                    R.LockTable();
                    Found := R.FindFirst();
                end;
        end;
        After := LastUsedRowVersion();
        Observer.Observe(StrSubstNo('%1/%2/k%3', Stmt, Flt, K), Format(After - Before, 0, 9));
    end;

    // Cell of the senders matrix on a RecordRef: as RecCellK.
    procedure RefCellK(var Observer: Codeunit "Probe Observer"; Iso: Text; Stmt: Text; Flt: Text; K: Integer)
    var
        R: RecordRef;
        W: Record "RVM Probe Keyed";
        RecId: RecordId;
        RvNo: Integer;
        Before: BigInteger;
        After: BigInteger;
        Found: Boolean;
        Cnt: Integer;
        I: Integer;
    begin
        PrepareK();
        RvNo := W.FieldNo(SystemRowVersion);
        W.Get(1000);
        RecId := W.RecordId;
        R.Open(80569);
        case Iso of
            'ReadCommitted':
                R.ReadIsolation := IsolationLevel::ReadCommitted;
            'ReadUncommitted':
                R.ReadIsolation := IsolationLevel::ReadUncommitted;
            'UpdLock':
                R.ReadIsolation := IsolationLevel::UpdLock;
            'RepeatableRead':
                R.ReadIsolation := IsolationLevel::RepeatableRead;
        end;
        case Flt of
            'rvfilter':
                R.Field(RvNo).SetFilter('>%1', Mark);
            'rvkey':
                begin
                    R.CurrentKeyIndex(KeyOf(R, RvNo));
                    R.Field(RvNo).SetFilter('>%1', Mark);
                end;
            'namekey':
                R.CurrentKeyIndex(KeyOf(R, W.FieldNo(Name)));
        end;
        case Stmt of
            'NextAfterFirst':
                Found := R.FindFirst();
            'NextAfterLast':
                Found := R.FindLast();
            'NextAfterSet':
                Found := R.FindSet();
            'CalcField':
                Found := R.FindFirst();
        end;
        for I := 1 to K do begin
            W.Init();
            W.Id := I;
            W.Insert();
        end;
        Before := LastUsedRowVersion();
        case Stmt of
            'Get':
                Found := R.Get(RecId);
            'FindFirst':
                Found := R.FindFirst();
            'FindSet':
                Found := R.FindSet();
            'FindSetTrue':
                Found := R.FindSet(true);
            'FindLast':
                Found := R.FindLast();
            'FindMinus':
                Found := R.Find('-');
            'NextAfterFirst', 'NextAfterLast', 'NextAfterSet':
                Cnt := R.Next();
            'Count':
                Cnt := R.Count();
            'IsEmpty':
                Found := R.IsEmpty();
            'CalcField':
                R.Field(W.FieldNo(ChildCount)).CalcField();
            'CalcSum':
                R.Field(W.FieldNo(Amount)).CalcSum();
            'LockFind':
                begin
                    R.LockTable();
                    Found := R.FindFirst();
                end;
        end;
        After := LastUsedRowVersion();
        Observer.Observe(StrSubstNo('%1/%2/k%3', Stmt, Flt, K), Format(After - Before, 0, 9));
    end;

}

codeunit 80539 "RVM Buffer Sizes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Narrow_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Narrow_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Narrow_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Narrow_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80524, 80524, 'plain', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_Wide60_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Wide60_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Wide60_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Wide60_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80525, 80525, 'plain', 101, false);
        Observer.Expect('empty-first', '4');
        Observer.Expect('empty-size', '4');
        Observer.Expect('empty-gap', '4');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '4');
        Observer.Expect('held-size', '4');
        Observer.Expect('held-gap', '4');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_Wide300_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Wide300_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Wide300_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Wide300_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80526, 80526, 'plain', 101, false);
        Observer.Expect('empty-first', '1');
        Observer.Expect('empty-size', '1');
        Observer.Expect('empty-gap', '1');
        Observer.Expect('empty-commit', '0');
        Observer.Expect('held-first', '1');
        Observer.Expect('held-size', '1');
        Observer.Expect('held-gap', '1');
        Observer.Expect('held-commit', '0');
    end;

    [Test]
    procedure Insert_Long_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Long_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Long_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Long_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80527, 80527, 'plain', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_ExtBase1_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_ExtBase1_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_ExtBase1_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_ExtBase1_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80528, 80528, 'plain', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_ExtBase3_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_ExtBase3_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_ExtBase3_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_ExtBase3_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80530, 80530, 'plain', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_MediaSet_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_MediaSet_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_MediaSet_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_MediaSet_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80534, 80534, 'plain', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_Media_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Media_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Media_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Media_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80535, 80535, 'plain', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_NoCompany_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_NoCompany_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_NoCompany_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_NoCompany_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80536, 80536, 'plain', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_Narrow_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Narrow_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Narrow_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Narrow_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80524, 80524, 'recref', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_Wide300_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Wide300_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Wide300_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Wide300_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80526, 80526, 'recref', 101, false);
        Observer.Expect('empty-first', '1');
        Observer.Expect('empty-size', '1');
        Observer.Expect('empty-gap', '1');
        Observer.Expect('empty-commit', '0');
        Observer.Expect('held-first', '1');
        Observer.Expect('held-size', '1');
        Observer.Expect('held-gap', '1');
        Observer.Expect('held-commit', '0');
    end;

    [Test]
    procedure Insert_ExtBase1_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_ExtBase1_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_ExtBase1_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_ExtBase1_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80528, 80528, 'recref', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_ExtBase3_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_ExtBase3_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_ExtBase3_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_ExtBase3_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80530, 80530, 'recref', 101, false);
        Observer.Expect('empty-first', '5');
        Observer.Expect('empty-size', '5');
        Observer.Expect('empty-gap', '5');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-first', '5');
        Observer.Expect('held-size', '5');
        Observer.Expect('held-gap', '5');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_MediaSet_Imported()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_MediaSet_Imported_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_MediaSet_Imported_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_MediaSet_Imported_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80534, 80534, 'media', 12, false);
        Observer.Expect('empty-rises', '1:+3 2:+4 3:+4 4:+4 5:+4 6:+4 7:+4 8:+4 9:+4 10:+4 11:+4 12:+4');
        Observer.Expect('empty-commit', '1');
        Observer.Expect('held-rises', '1:+3 2:+4 3:+4 4:+4 5:+4 6:+4 7:+4 8:+4 9:+4 10:+4 11:+4 12:+4');
        Observer.Expect('held-commit', '1');
    end;

    [Test]
    procedure Insert_Media_Imported()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Media_Imported_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Media_Imported_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Media_Imported_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80535, 80535, 'media', 12, false);
        Observer.Expect('empty-rises', '1:+2 2:+2 3:+2 4:+2 5:+7 6:+2 7:+2 8:+2 9:+2 10:+7 11:+2 12:+2');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('held-rises', '1:+2 2:+2 3:+2 4:+2 5:+7 6:+2 7:+2 8:+2 9:+2 10:+7 11:+2 12:+2');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_MediaSet_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_MediaSet_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_MediaSet_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_MediaSet_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80534, 80534, 'recref', 12, false);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_NoCompany_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_NoCompany_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_NoCompany_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_NoCompany_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80536, 80536, 'recref', 12, false);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Sweep_Mixed010()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed010_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed010_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed010_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80105);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed020()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed020_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed020_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed020_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80106);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed030()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed030_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed030_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed030_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80107);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed040()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed040_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed040_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed040_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80108);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed050()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed050_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed050_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed050_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80109);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed055()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed055_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed055_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed055_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80110);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed058()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed058_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed058_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed058_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80111);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed060()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed060_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed060_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed060_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80112);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed062()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed062_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed062_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed062_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80113);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed064()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed064_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed064_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed064_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80114);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed070()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed070_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed070_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed070_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80115);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed080()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed080_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed080_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed080_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80116);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed090()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed090_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed090_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed090_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80117);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed100()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed100_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed100_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed100_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80118);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed120()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed120_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed120_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed120_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80119);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed150()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed150_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed150_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed150_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80120);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed180()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed180_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed180_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed180_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80121);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed200()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed200_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed200_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed200_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80122);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed250()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed250_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed250_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed250_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80123);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed300()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed300_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed300_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed300_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80124);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Int060()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Int060_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Int060_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Int060_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80125);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Int300()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Int300_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Int300_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Int300_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80126);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Text30x060()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Text30x060_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Text30x060_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Text30x060_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80127);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Text250x060()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Text250x060_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Text250x060_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Text250x060_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80128);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed041()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed041_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed041_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed041_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80151);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed042()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed042_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed042_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed042_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80152);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed043()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed043_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed043_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed043_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80153);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed044()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed044_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed044_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed044_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80154);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed045()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed045_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed045_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed045_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80155);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed046()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed046_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed046_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed046_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80156);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed047()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed047_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed047_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed047_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80157);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed048()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed048_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed048_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed048_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80158);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed049()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed049_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed049_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed049_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80159);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed061()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed061_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed061_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed061_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80160);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed091()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed091_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed091_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed091_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80161);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed092()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed092_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed092_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed092_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80162);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed093()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed093_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed093_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed093_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80163);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed094()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed094_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed094_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed094_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80164);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed095()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed095_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed095_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed095_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80165);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed096()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed096_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed096_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed096_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80166);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed097()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed097_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed097_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed097_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80167);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed098()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed098_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed098_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed098_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80168);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed099()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed099_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed099_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed099_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80169);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed181()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed181_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed181_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed181_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80170);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed182()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed182_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed182_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed182_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80171);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed183()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed183_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed183_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed183_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80172);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed184()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed184_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed184_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed184_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80173);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed185()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed185_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed185_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed185_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80174);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed186()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed186_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed186_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed186_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80175);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed187()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed187_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed187_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed187_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80176);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed188()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed188_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed188_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed188_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80177);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed189()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed189_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed189_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed189_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80178);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed190()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed190_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed190_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed190_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80179);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed191()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed191_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed191_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed191_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80180);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed192()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed192_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed192_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed192_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80181);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed193()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed193_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed193_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed193_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80182);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed194()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed194_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed194_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed194_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80183);
        Observer.Expect('sweep-first', '2');
        Observer.Expect('sweep-size', '2');
        Observer.Expect('sweep-gap', '2');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed195()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed195_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed195_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed195_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80184);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed196()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed196_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed196_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed196_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80185);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed197()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed197_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed197_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed197_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80186);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed198()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed198_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed198_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed198_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80187);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Mixed199()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Mixed199_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Mixed199_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Mixed199_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80188);
        Observer.Expect('sweep-first', '1');
        Observer.Expect('sweep-size', '1');
        Observer.Expect('sweep-gap', '1');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_FlowFields30Stored30()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_FlowFields30Stored30_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_FlowFields30Stored30_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_FlowFields30Stored30_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80190);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_FlowFields30Stored40()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_FlowFields30Stored40_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_FlowFields30Stored40_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_FlowFields30Stored40_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80191);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_Disabled30Of60()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_Disabled30Of60_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_Disabled30Of60_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_Disabled30Of60_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80192);
        Observer.Expect('sweep-first', '5');
        Observer.Expect('sweep-size', '5');
        Observer.Expect('sweep-gap', '5');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_ExtBase30Ext30()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_ExtBase30Ext30_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_ExtBase30Ext30_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_ExtBase30Ext30_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80193);
        Observer.Expect('sweep-first', '4');
        Observer.Expect('sweep-size', '4');
        Observer.Expect('sweep-gap', '4');
        Observer.Expect('sweep-commit', '0');
    end;

    [Test]
    procedure Sweep_ExtBase20Ext3x20()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Sweep_ExtBase20Ext3x20_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Sweep_ExtBase20Ext3x20_Body(Observer);
        Observer.Verify();
    end;

    local procedure Sweep_ExtBase20Ext3x20_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RunSweep(Observer, 80197);
        Observer.Expect('sweep-first', '3');
        Observer.Expect('sweep-size', '3');
        Observer.Expect('sweep-gap', '3');
        Observer.Expect('sweep-commit', '0');
    end;
}

codeunit 80540 "RVM Buffer Switches"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Control_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Control_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Control_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Control_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80548, 80548, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Control_True()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Control_True_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Control_True_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Control_True_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80548, 80548, 'true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Control_WithSystemId()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Control_WithSystemId_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Control_WithSystemId_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Control_WithSystemId_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80548, 80548, 'sysid', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Control_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Control_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Control_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Control_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80548, 80548, 'recref', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Control_RecordRefTrue()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Control_RecordRefTrue_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Control_RecordRefTrue_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Control_RecordRefTrue_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80548, 80548, 'recref-true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Control_InOnValidate()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Control_InOnValidate_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Control_InOnValidate_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Control_InOnValidate_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80562, 80548, 'validate', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_KeyOnRowVersion_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_KeyOnRowVersion_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_KeyOnRowVersion_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_KeyOnRowVersion_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80549, 80549, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_KeyOnRowVersion_True()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_KeyOnRowVersion_True_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_KeyOnRowVersion_True_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_KeyOnRowVersion_True_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80549, 80549, 'true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_KeyOnRowVersion_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_KeyOnRowVersion_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_KeyOnRowVersion_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_KeyOnRowVersion_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80549, 80549, 'recref', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_ExtensionKeyOnRowVersion_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_ExtensionKeyOnRowVersion_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_ExtensionKeyOnRowVersion_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_ExtensionKeyOnRowVersion_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80550, 80550, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_ExtensionKeyOnRowVersion_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_ExtensionKeyOnRowVersion_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_ExtensionKeyOnRowVersion_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_ExtensionKeyOnRowVersion_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80550, 80550, 'recref', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_TimestampField_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_TimestampField_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_TimestampField_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_TimestampField_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80552, 80552, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_SiftKey_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_SiftKey_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_SiftKey_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_SiftKey_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80553, 80553, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_SiftKey_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_SiftKey_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_SiftKey_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_SiftKey_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80553, 80553, 'recref', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_OnInsertBody_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_OnInsertBody_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_OnInsertBody_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_OnInsertBody_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80554, 80554, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_OnInsertBody_True()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_OnInsertBody_True_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_OnInsertBody_True_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_OnInsertBody_True_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80554, 80554, 'true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '1');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_OnInsertBody_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_OnInsertBody_RecordRef_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_OnInsertBody_RecordRef_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_OnInsertBody_RecordRef_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80554, 80554, 'recref', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_OnInsertBody_RecordRefTrue()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_OnInsertBody_RecordRefTrue_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_OnInsertBody_RecordRefTrue_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_OnInsertBody_RecordRefTrue_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80554, 80554, 'recref-true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '1');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_OnInsertEmpty_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_OnInsertEmpty_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_OnInsertEmpty_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_OnInsertEmpty_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80555, 80555, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_OnInsertEmpty_True()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_OnInsertEmpty_True_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_OnInsertEmpty_True_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_OnInsertEmpty_True_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80555, 80555, 'true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Subscribed_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Subscribed_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Subscribed_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Subscribed_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80556, 80556, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', 'before');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Subscribed_True()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Subscribed_True_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Subscribed_True_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Subscribed_True_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80556, 80556, 'true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', 'before');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_Subscribed_RecordRefTrue()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_Subscribed_RecordRefTrue_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_Subscribed_RecordRefTrue_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_Subscribed_RecordRefTrue_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80556, 80556, 'recref-true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', 'before');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_DbTriggerUnbound_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_DbTriggerUnbound_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_DbTriggerUnbound_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_DbTriggerUnbound_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80560, 80560, 'plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
    end;

    [Test]
    procedure Insert_DbTriggerBound_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_DbTriggerBound_Plain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_DbTriggerBound_Plain_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_DbTriggerBound_Plain_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80561, 80561, 'dbtrig-plain', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
        Observer.Expect('db-trigger-calls', '24');
    end;

    [Test]
    procedure Insert_DbTriggerBound_True()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Insert_DbTriggerBound_True_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Insert_DbTriggerBound_True_Body(Observer);
        Observer.Verify();
    end;

    local procedure Insert_DbTriggerBound_True_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.Run(Observer, 80563, 80563, 'dbtrig-true', 12, true);
        Observer.Expect('empty-rises', '5:+5 10:+5');
        Observer.Expect('empty-commit', '2');
        Observer.Expect('first-name', '');
        Observer.Expect('first-amount', '0');
        Observer.Expect('held-rises', '5:+5 10:+5');
        Observer.Expect('held-commit', '2');
        Observer.Expect('db-trigger-calls', '24');
    end;
}

codeunit 80541 "RVM Buffer Senders"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure Senders_Rec_Default_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_Default_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_Default_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_Default_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'Default', 'Get', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'Get', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'FindFirst', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'FindFirst', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'FindSet', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'FindSet', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'NextAfterSet', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'NextAfterSet', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'Count', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'Count', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'IsEmpty', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'IsEmpty', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'Get', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'Default', 'Get', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'Default', 'FindFirst', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'Default', 'FindFirst', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'Default', 'FindSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'Default', 'FindSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'Default', 'NextAfterSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'Default', 'NextAfterSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'Default', 'Count', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'Default', 'Count', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'Default', 'IsEmpty', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'Default', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Rec_ReadCommitted_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_ReadCommitted_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_ReadCommitted_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_ReadCommitted_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'ReadCommitted', 'Get', 'none', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'Get', 'none', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindFirst', 'none', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindFirst', 'none', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindSet', 'none', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindSet', 'none', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'none', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'none', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'Count', 'none', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'Count', 'none', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'IsEmpty', 'none', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'IsEmpty', 'none', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'Get', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'Get', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindFirst', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindFirst', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'FindSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'Count', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'Count', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadCommitted', 'IsEmpty', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadCommitted', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Rec_ReadUncommitted_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_ReadUncommitted_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_ReadUncommitted_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_ReadUncommitted_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Get', 'none', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Get', 'none', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindFirst', 'none', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindFirst', 'none', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindSet', 'none', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindSet', 'none', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'none', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'none', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Count', 'none', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Count', 'none', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'none', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'none', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Get', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Get', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindFirst', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindFirst', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'FindSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Count', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'Count', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Rec_UpdLock_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_UpdLock_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_UpdLock_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_UpdLock_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'UpdLock', 'Get', 'none', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'Get', 'none', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'FindFirst', 'none', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'FindFirst', 'none', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'FindSet', 'none', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'FindSet', 'none', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'NextAfterSet', 'none', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'NextAfterSet', 'none', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'Count', 'none', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'Count', 'none', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'IsEmpty', 'none', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'IsEmpty', 'none', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'Get', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'Get', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'FindFirst', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'FindFirst', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'FindSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'FindSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'NextAfterSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'NextAfterSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'Count', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'Count', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'UpdLock', 'IsEmpty', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'UpdLock', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Rec_RepeatableRead_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_RepeatableRead_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_RepeatableRead_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_RepeatableRead_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'RepeatableRead', 'Get', 'none', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'Get', 'none', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindFirst', 'none', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindFirst', 'none', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindSet', 'none', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindSet', 'none', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'none', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'none', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'Count', 'none', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'Count', 'none', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'IsEmpty', 'none', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'IsEmpty', 'none', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'Get', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'Get', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindFirst', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindFirst', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'FindSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'Count', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'Count', 'rvfilter', 4);
        Steps.RecCellP(Observer, 'RepeatableRead', 'IsEmpty', 'rvfilter', 1);
        Steps.RecCellP(Observer, 'RepeatableRead', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Ref_Default_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_Default_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_Default_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_Default_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'Default', 'Get', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'Get', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'FindFirst', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'FindFirst', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'FindSet', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'FindSet', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'NextAfterSet', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'NextAfterSet', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'Count', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'Count', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'IsEmpty', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'IsEmpty', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'Get', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'Default', 'Get', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'Default', 'FindFirst', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'Default', 'FindFirst', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'Default', 'FindSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'Default', 'FindSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'Default', 'NextAfterSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'Default', 'NextAfterSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'Default', 'Count', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'Default', 'Count', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'Default', 'IsEmpty', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'Default', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Ref_ReadCommitted_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_ReadCommitted_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_ReadCommitted_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_ReadCommitted_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'ReadCommitted', 'Get', 'none', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'Get', 'none', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindFirst', 'none', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindFirst', 'none', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindSet', 'none', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindSet', 'none', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'none', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'none', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'Count', 'none', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'Count', 'none', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'IsEmpty', 'none', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'IsEmpty', 'none', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'Get', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'Get', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindFirst', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindFirst', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'FindSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'NextAfterSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'Count', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'Count', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadCommitted', 'IsEmpty', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadCommitted', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Ref_ReadUncommitted_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_ReadUncommitted_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_ReadUncommitted_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_ReadUncommitted_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Get', 'none', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Get', 'none', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindFirst', 'none', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindFirst', 'none', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindSet', 'none', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindSet', 'none', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'none', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'none', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Count', 'none', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Count', 'none', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'none', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'none', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Get', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Get', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindFirst', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindFirst', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'FindSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'NextAfterSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Count', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'Count', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'ReadUncommitted', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Ref_UpdLock_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_UpdLock_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_UpdLock_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_UpdLock_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'UpdLock', 'Get', 'none', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'Get', 'none', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'FindFirst', 'none', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'FindFirst', 'none', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'FindSet', 'none', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'FindSet', 'none', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'NextAfterSet', 'none', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'NextAfterSet', 'none', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'Count', 'none', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'Count', 'none', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'IsEmpty', 'none', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'IsEmpty', 'none', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'Get', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'Get', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'FindFirst', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'FindFirst', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'FindSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'FindSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'NextAfterSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'NextAfterSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'Count', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'Count', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'UpdLock', 'IsEmpty', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'UpdLock', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Ref_RepeatableRead_Basics()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_RepeatableRead_Basics_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_RepeatableRead_Basics_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_RepeatableRead_Basics_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'RepeatableRead', 'Get', 'none', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'Get', 'none', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindFirst', 'none', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindFirst', 'none', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindSet', 'none', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindSet', 'none', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'none', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'none', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'Count', 'none', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'Count', 'none', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'IsEmpty', 'none', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'IsEmpty', 'none', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'Get', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'Get', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindFirst', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindFirst', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'FindSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'NextAfterSet', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'Count', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'Count', 'rvfilter', 4);
        Steps.RefCellP(Observer, 'RepeatableRead', 'IsEmpty', 'rvfilter', 1);
        Steps.RefCellP(Observer, 'RepeatableRead', 'IsEmpty', 'rvfilter', 4);
        Observer.Expect('Get/none/k1', '1');
        Observer.Expect('Get/none/k4', '4');
        Observer.Expect('FindFirst/none/k1', '1');
        Observer.Expect('FindFirst/none/k4', '4');
        Observer.Expect('FindSet/none/k1', '1');
        Observer.Expect('FindSet/none/k4', '4');
        Observer.Expect('NextAfterSet/none/k1', '1');
        Observer.Expect('NextAfterSet/none/k4', '4');
        Observer.Expect('Count/none/k1', '1');
        Observer.Expect('Count/none/k4', '4');
        Observer.Expect('IsEmpty/none/k1', '1');
        Observer.Expect('IsEmpty/none/k4', '4');
        Observer.Expect('Get/rvfilter/k1', '1');
        Observer.Expect('Get/rvfilter/k4', '4');
        Observer.Expect('FindFirst/rvfilter/k1', '1');
        Observer.Expect('FindFirst/rvfilter/k4', '4');
        Observer.Expect('FindSet/rvfilter/k1', '1');
        Observer.Expect('FindSet/rvfilter/k4', '4');
        Observer.Expect('NextAfterSet/rvfilter/k1', '1');
        Observer.Expect('NextAfterSet/rvfilter/k4', '4');
        Observer.Expect('Count/rvfilter/k1', '1');
        Observer.Expect('Count/rvfilter/k4', '4');
        Observer.Expect('IsEmpty/rvfilter/k1', '1');
        Observer.Expect('IsEmpty/rvfilter/k4', '4');
    end;

    [Test]
    procedure Senders_Rec_Others_K1()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_Others_K1_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_Others_K1_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_Others_K1_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'Default', 'FindLast', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'NextAfterFirst', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'NextAfterLast', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'FindSetTrue', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'CalcFields', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'CalcSums', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'AutoCalc', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'MarkedFind', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'MarkedCount', 'none', 1);
        Steps.RecCellP(Observer, 'Default', 'LockFind', 'none', 1);
        Observer.Expect('FindLast/none/k1', '1');
        Observer.Expect('NextAfterFirst/none/k1', '1');
        Observer.Expect('NextAfterLast/none/k1', '1');
        Observer.Expect('FindSetTrue/none/k1', '1');
        Observer.Expect('CalcFields/none/k1', '0');
        Observer.Expect('CalcSums/none/k1', '1');
        Observer.Expect('AutoCalc/none/k1', '1');
        Observer.Expect('MarkedFind/none/k1', '1');
        Observer.Expect('MarkedCount/none/k1', '1');
        Observer.Expect('LockFind/none/k1', '1');
    end;

    [Test]
    procedure Senders_Ref_Others_K1()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_Others_K1_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_Others_K1_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_Others_K1_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'Default', 'FindLast', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'FindMinus', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'FindSetTrue', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'NextAfterFirst', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'NextAfterLast', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'CalcField', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'CalcSum', 'none', 1);
        Steps.RefCellP(Observer, 'Default', 'LockFind', 'none', 1);
        Observer.Expect('FindLast/none/k1', '1');
        Observer.Expect('FindMinus/none/k1', '1');
        Observer.Expect('FindSetTrue/none/k1', '1');
        Observer.Expect('NextAfterFirst/none/k1', '1');
        Observer.Expect('NextAfterLast/none/k1', '1');
        Observer.Expect('CalcField/none/k1', '0');
        Observer.Expect('CalcSum/none/k1', '1');
        Observer.Expect('LockFind/none/k1', '1');
    end;

    [Test]
    procedure Senders_Rec_Others_K2()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_Others_K2_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_Others_K2_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_Others_K2_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'Default', 'FindLast', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'NextAfterFirst', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'NextAfterLast', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'FindSetTrue', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'CalcFields', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'CalcSums', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'AutoCalc', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'MarkedFind', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'MarkedCount', 'none', 2);
        Steps.RecCellP(Observer, 'Default', 'LockFind', 'none', 2);
        Observer.Expect('FindLast/none/k2', '2');
        Observer.Expect('NextAfterFirst/none/k2', '2');
        Observer.Expect('NextAfterLast/none/k2', '2');
        Observer.Expect('FindSetTrue/none/k2', '2');
        Observer.Expect('CalcFields/none/k2', '0');
        Observer.Expect('CalcSums/none/k2', '2');
        Observer.Expect('AutoCalc/none/k2', '2');
        Observer.Expect('MarkedFind/none/k2', '2');
        Observer.Expect('MarkedCount/none/k2', '2');
        Observer.Expect('LockFind/none/k2', '2');
    end;

    [Test]
    procedure Senders_Ref_Others_K2()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_Others_K2_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_Others_K2_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_Others_K2_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'Default', 'FindLast', 'none', 2);
        Steps.RefCellP(Observer, 'Default', 'FindMinus', 'none', 2);
        Steps.RefCellP(Observer, 'Default', 'FindSetTrue', 'none', 2);
        Steps.RefCellP(Observer, 'Default', 'NextAfterFirst', 'none', 2);
        Steps.RefCellP(Observer, 'Default', 'NextAfterLast', 'none', 2);
        Steps.RefCellP(Observer, 'Default', 'CalcField', 'none', 2);
        Steps.RefCellP(Observer, 'Default', 'CalcSum', 'none', 2);
        Steps.RefCellP(Observer, 'Default', 'LockFind', 'none', 2);
        Observer.Expect('FindLast/none/k2', '2');
        Observer.Expect('FindMinus/none/k2', '2');
        Observer.Expect('FindSetTrue/none/k2', '2');
        Observer.Expect('NextAfterFirst/none/k2', '2');
        Observer.Expect('NextAfterLast/none/k2', '2');
        Observer.Expect('CalcField/none/k2', '0');
        Observer.Expect('CalcSum/none/k2', '2');
        Observer.Expect('LockFind/none/k2', '2');
    end;

    [Test]
    procedure Senders_Rec_Others_K4()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Rec_Others_K4_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Rec_Others_K4_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Rec_Others_K4_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'Default', 'FindLast', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'NextAfterFirst', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'NextAfterLast', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'FindSetTrue', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'CalcFields', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'CalcSums', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'AutoCalc', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'MarkedFind', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'MarkedCount', 'none', 4);
        Steps.RecCellP(Observer, 'Default', 'LockFind', 'none', 4);
        Observer.Expect('FindLast/none/k4', '4');
        Observer.Expect('NextAfterFirst/none/k4', '4');
        Observer.Expect('NextAfterLast/none/k4', '4');
        Observer.Expect('FindSetTrue/none/k4', '4');
        Observer.Expect('CalcFields/none/k4', '0');
        Observer.Expect('CalcSums/none/k4', '4');
        Observer.Expect('AutoCalc/none/k4', '4');
        Observer.Expect('MarkedFind/none/k4', '4');
        Observer.Expect('MarkedCount/none/k4', '4');
        Observer.Expect('LockFind/none/k4', '4');
    end;

    [Test]
    procedure Senders_Ref_Others_K4()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Ref_Others_K4_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Ref_Others_K4_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Ref_Others_K4_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RefCellP(Observer, 'Default', 'FindLast', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'FindMinus', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'FindSetTrue', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'NextAfterFirst', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'NextAfterLast', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'CalcField', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'CalcSum', 'none', 4);
        Steps.RefCellP(Observer, 'Default', 'LockFind', 'none', 4);
        Observer.Expect('FindLast/none/k4', '4');
        Observer.Expect('FindMinus/none/k4', '4');
        Observer.Expect('FindSetTrue/none/k4', '4');
        Observer.Expect('NextAfterFirst/none/k4', '4');
        Observer.Expect('NextAfterLast/none/k4', '4');
        Observer.Expect('CalcField/none/k4', '0');
        Observer.Expect('CalcSum/none/k4', '4');
        Observer.Expect('LockFind/none/k4', '4');
    end;

    [Test]
    procedure Senders_Keys_K1()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Keys_K1_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Keys_K1_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Keys_K1_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'Default', 'FindFirst', 'namekey', 1);
        Steps.RecCellP(Observer, 'Default', 'FindSet', 'namekey', 1);
        Steps.RecCellP(Observer, 'Default', 'Count', 'namekey', 1);
        Steps.RecCellP(Observer, 'Default', 'NextAfterSet', 'namekey', 1);
        Steps.RecCellK(Observer, 'Default', 'FindFirst', 'rvkey', 1);
        Steps.RecCellK(Observer, 'Default', 'FindSet', 'rvkey', 1);
        Steps.RecCellK(Observer, 'Default', 'Count', 'rvkey', 1);
        Steps.RecCellK(Observer, 'Default', 'NextAfterSet', 'rvkey', 1);
        Steps.RefCellP(Observer, 'Default', 'FindFirst', 'namekey', 1);
        Steps.RefCellP(Observer, 'Default', 'FindSet', 'namekey', 1);
        Steps.RefCellP(Observer, 'Default', 'Count', 'namekey', 1);
        Steps.RefCellP(Observer, 'Default', 'NextAfterSet', 'namekey', 1);
        Steps.RefCellK(Observer, 'Default', 'FindFirst', 'rvkey', 1);
        Steps.RefCellK(Observer, 'Default', 'FindSet', 'rvkey', 1);
        Steps.RefCellK(Observer, 'Default', 'Count', 'rvkey', 1);
        Steps.RefCellK(Observer, 'Default', 'NextAfterSet', 'rvkey', 1);
        Steps.RecCellK(Observer, 'ReadCommitted', 'FindSet', 'rvkey', 1);
        Steps.RecCellK(Observer, 'ReadCommitted', 'NextAfterSet', 'rvkey', 1);
        Steps.RefCellK(Observer, 'ReadCommitted', 'FindSet', 'rvkey', 1);
        Steps.RefCellK(Observer, 'ReadCommitted', 'NextAfterSet', 'rvkey', 1);
        Observer.Expect('FindFirst/namekey/k1', '1');
        Observer.Expect('FindSet/namekey/k1', '1');
        Observer.Expect('Count/namekey/k1', '1');
        Observer.Expect('NextAfterSet/namekey/k1', '1');
        Observer.Expect('FindFirst/rvkey/k1', '1');
        Observer.Expect('FindSet/rvkey/k1', '1');
        Observer.Expect('Count/rvkey/k1', '1');
        Observer.Expect('NextAfterSet/rvkey/k1', '1');
        Observer.Expect('FindFirst/namekey/k1', '1');
        Observer.Expect('FindSet/namekey/k1', '1');
        Observer.Expect('Count/namekey/k1', '1');
        Observer.Expect('NextAfterSet/namekey/k1', '1');
        Observer.Expect('FindFirst/rvkey/k1', '1');
        Observer.Expect('FindSet/rvkey/k1', '1');
        Observer.Expect('Count/rvkey/k1', '1');
        Observer.Expect('NextAfterSet/rvkey/k1', '1');
        Observer.Expect('FindSet/rvkey/k1', '1');
        Observer.Expect('NextAfterSet/rvkey/k1', '1');
        Observer.Expect('FindSet/rvkey/k1', '1');
        Observer.Expect('NextAfterSet/rvkey/k1', '1');
    end;

    [Test]
    procedure Senders_Keys_K4()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Senders_Keys_K4_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Senders_Keys_K4_Body(Observer);
        Observer.Verify();
    end;

    local procedure Senders_Keys_K4_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVM Steps";
    begin
        Steps.RecCellP(Observer, 'Default', 'FindFirst', 'namekey', 4);
        Steps.RecCellP(Observer, 'Default', 'FindSet', 'namekey', 4);
        Steps.RecCellP(Observer, 'Default', 'Count', 'namekey', 4);
        Steps.RecCellP(Observer, 'Default', 'NextAfterSet', 'namekey', 4);
        Steps.RecCellK(Observer, 'Default', 'FindFirst', 'rvkey', 4);
        Steps.RecCellK(Observer, 'Default', 'FindSet', 'rvkey', 4);
        Steps.RecCellK(Observer, 'Default', 'Count', 'rvkey', 4);
        Steps.RecCellK(Observer, 'Default', 'NextAfterSet', 'rvkey', 4);
        Steps.RefCellP(Observer, 'Default', 'FindFirst', 'namekey', 4);
        Steps.RefCellP(Observer, 'Default', 'FindSet', 'namekey', 4);
        Steps.RefCellP(Observer, 'Default', 'Count', 'namekey', 4);
        Steps.RefCellP(Observer, 'Default', 'NextAfterSet', 'namekey', 4);
        Steps.RefCellK(Observer, 'Default', 'FindFirst', 'rvkey', 4);
        Steps.RefCellK(Observer, 'Default', 'FindSet', 'rvkey', 4);
        Steps.RefCellK(Observer, 'Default', 'Count', 'rvkey', 4);
        Steps.RefCellK(Observer, 'Default', 'NextAfterSet', 'rvkey', 4);
        Steps.RecCellK(Observer, 'ReadCommitted', 'FindSet', 'rvkey', 4);
        Steps.RecCellK(Observer, 'ReadCommitted', 'NextAfterSet', 'rvkey', 4);
        Steps.RefCellK(Observer, 'ReadCommitted', 'FindSet', 'rvkey', 4);
        Steps.RefCellK(Observer, 'ReadCommitted', 'NextAfterSet', 'rvkey', 4);
        Observer.Expect('FindFirst/namekey/k4', '4');
        Observer.Expect('FindSet/namekey/k4', '4');
        Observer.Expect('Count/namekey/k4', '4');
        Observer.Expect('NextAfterSet/namekey/k4', '4');
        Observer.Expect('FindFirst/rvkey/k4', '4');
        Observer.Expect('FindSet/rvkey/k4', '4');
        Observer.Expect('Count/rvkey/k4', '4');
        Observer.Expect('NextAfterSet/rvkey/k4', '4');
        Observer.Expect('FindFirst/namekey/k4', '4');
        Observer.Expect('FindSet/namekey/k4', '4');
        Observer.Expect('Count/namekey/k4', '4');
        Observer.Expect('NextAfterSet/namekey/k4', '4');
        Observer.Expect('FindFirst/rvkey/k4', '4');
        Observer.Expect('FindSet/rvkey/k4', '4');
        Observer.Expect('Count/rvkey/k4', '4');
        Observer.Expect('NextAfterSet/rvkey/k4', '4');
        Observer.Expect('FindSet/rvkey/k4', '4');
        Observer.Expect('NextAfterSet/rvkey/k4', '4');
        Observer.Expect('FindSet/rvkey/k4', '4');
        Observer.Expect('NextAfterSet/rvkey/k4', '4');
    end;
}

