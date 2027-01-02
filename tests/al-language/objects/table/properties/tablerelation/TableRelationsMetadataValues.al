// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// BC versions: every version in the CI matrix
//
// The relations the Condition Value tests of codeunit "Test Table Relations Metadata" read: one field per
// (condition field type, const or filter form), so that every form has a row of its own.
// local object: the relation definitions are what is under test.

table 73940 "REL Meta Value Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Cond Integer"; Integer) { }
        field(3; "Cond BigInteger"; BigInteger) { }
        field(4; "Cond Decimal"; Decimal) { }
        field(5; "Cond Boolean"; Boolean) { }
        field(6; "Cond Code"; Code[20]) { }
        field(7; "Cond Text"; Text[20]) { }
        field(8; "Cond Option"; Option) { OptionMembers = " ",A,"B C"; }
        field(9; "Cond Enum"; Enum "REL Meta Value Seq") { }
        field(10; "Cond EnumWithGaps"; Enum "REL Meta Value Gap") { }
        field(11; "Cond Date"; Date) { }
        field(12; "Cond Time"; Time) { }
        field(13; "Cond DateTime"; DateTime) { }
        field(14; "Cond Guid"; Guid) { }
        field(15; "Cond Duration"; Duration) { }
        field(16; "Cond DateFormula"; DateFormula) { }
        field(18; "Cond FlowFieldInteger"; Integer) { FieldClass = FlowField;
            CalcFormula = count("REL Meta Value Count" where(Line = field(Id))); }
        field(19; "Cond FlowFieldBoolean"; Boolean) { FieldClass = FlowField;
            CalcFormula = exist("REL Meta Value Count" where(Line = field(Id))); }
        field(20; "Cond FlowFilter"; Code[10]) { FieldClass = FlowFilter; }
        field(100; F100; Code[20]) { TableRelation = if ("Cond Integer" = const(5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(101; F101; Code[20]) { TableRelation = if ("Cond Integer" = const(0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(102; F102; Code[20]) { TableRelation = if ("Cond Integer" = const(-5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(103; F103; Code[20]) { TableRelation = if ("Cond Integer" = const(007)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(104; F104; Code[20]) { TableRelation = if ("Cond Integer" = const(2000000000)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(105; F105; Code[20]) { TableRelation = if ("Cond Integer" = const( - 5 )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(106; F106; Code[20]) { TableRelation = if ("Cond Integer" = const(-0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(107; F107; Code[20]) { TableRelation = if ("Cond Integer" = const( 5 )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(108; F108; Code[20]) { TableRelation = if ("Cond Integer" = const(-007)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(109; F109; Code[20]) { TableRelation = if ("Cond Integer" = filter(1|2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(110; F110; Code[20]) { TableRelation = if ("Cond Integer" = filter(1 | 2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(111; F111; Code[20]) { TableRelation = if ("Cond Integer" = filter(<>0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(112; F112; Code[20]) { TableRelation = if ("Cond Integer" = filter(<> 0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(113; F113; Code[20]) { TableRelation = if ("Cond Integer" = filter(1 .. 3)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(114; F114; Code[20]) { TableRelation = if ("Cond Integer" = filter(> 1 & < 5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(115; F115; Code[20]) { TableRelation = if ("Cond Integer" = filter(>= 1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(116; F116; Code[20]) { TableRelation = if ("Cond Integer" = filter(<= 3)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(117; F117; Code[20]) { TableRelation = if ("Cond Integer" = filter(.. 5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(118; F118; Code[20]) { TableRelation = if ("Cond Integer" = filter(5 ..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(119; F119; Code[20]) { TableRelation = if ("Cond Integer" = filter(-5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(120; F120; Code[20]) { TableRelation = if ("Cond Integer" = filter(-5 .. -1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(121; F121; Code[20]) { TableRelation = if ("Cond Integer" = filter(007)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(122; F122; Code[20]) { TableRelation = if ("Cond Integer" = filter('5')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(123; F123; Code[20]) { TableRelation = if ("Cond Integer" = filter(5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(124; F124; Code[20]) { TableRelation = if ("Cond Integer" = filter( 7 )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(125; F125; Code[20]) { TableRelation = if ("Cond Integer" = filter(1..3|5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(126; F126; Code[20]) { TableRelation = if ("Cond Integer" = filter(> 1 & <> 3)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(127; F127; Code[20]) { TableRelation = if ("Cond Integer" = filter(- 5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(128; F128; Code[20]) { TableRelation = if ("Cond Integer" = filter(007 .. 010)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(129; F129; Code[20]) { TableRelation = if ("Cond Integer" = filter(<>007)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(130; F130; Code[20]) { TableRelation = if ("Cond Integer" = filter(1|2|3|4|5|6|7|8|9|10|11|12|13|14|15)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(131; F131; Code[20]) { TableRelation = if ("Cond Integer" = filter('1|2')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(132; F132; Code[20]) { TableRelation = if ("Cond Integer" = filter('> 1')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(133; F133; Code[20]) { TableRelation = if ("Cond Integer" = filter('007')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(134; F134; Code[20]) { TableRelation = if ("Cond Integer" = filter(<1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(135; F135; Code[20]) { TableRelation = if ("Cond Integer" = filter(>1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(136; F136; Code[20]) { TableRelation = if ("Cond Integer" = filter(<=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(137; F137; Code[20]) { TableRelation = if ("Cond Integer" = filter(>=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(138; F138; Code[20]) { TableRelation = if ("Cond Integer" = filter(<>1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(139; F139; Code[20]) { TableRelation = if ("Cond Integer" = filter(=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(140; F140; Code[20]) { TableRelation = if ("Cond Integer" = filter(1|9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(141; F141; Code[20]) { TableRelation = if ("Cond Integer" = filter(<>1&<>9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(142; F142; Code[20]) { TableRelation = if ("Cond Integer" = filter(1..9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(143; F143; Code[20]) { TableRelation = if ("Cond Integer" = filter(..9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(144; F144; Code[20]) { TableRelation = if ("Cond Integer" = filter(1..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(145; F145; Code[20]) { TableRelation = if ("Cond Integer" = filter((1))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(146; F146; Code[20]) { TableRelation = if ("Cond Integer" = filter(1|
 2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(147; F147; Code[20]) { TableRelation = if ("Cond Integer" = filter(1 /*c*/ |2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(148; F148; Code[20]) { TableRelation = if ("Cond Integer" = filter(>1|<>2&<3)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(149; F149; Code[20]) { TableRelation = if ("Cond Integer" = filter(-007)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(150; F150; Code[20]) { TableRelation = if ("Cond BigInteger" = const(5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(151; F151; Code[20]) { TableRelation = if ("Cond BigInteger" = const(-5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(152; F152; Code[20]) { TableRelation = if ("Cond BigInteger" = const(007)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(153; F153; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(> 5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(154; F154; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(007)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(155; F155; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(<1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(156; F156; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(>1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(157; F157; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(<=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(158; F158; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(>=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(159; F159; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(<>1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(160; F160; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(161; F161; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(1|9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(162; F162; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(<>1&<>9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(163; F163; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(1..9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(164; F164; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(..9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(165; F165; Code[20]) { TableRelation = if ("Cond BigInteger" = filter(1..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(166; F166; Code[20]) { TableRelation = if ("Cond BigInteger" = filter((1))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(167; F167; Code[20]) { TableRelation = if ("Cond Decimal" = const(1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(168; F168; Code[20]) { TableRelation = if ("Cond Decimal" = const(1.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(169; F169; Code[20]) { TableRelation = if ("Cond Decimal" = const(2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(170; F170; Code[20]) { TableRelation = if ("Cond Decimal" = const(-1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(171; F171; Code[20]) { TableRelation = if ("Cond Decimal" = const(0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(172; F172; Code[20]) { TableRelation = if ("Cond Decimal" = const(0.0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(173; F173; Code[20]) { TableRelation = if ("Cond Decimal" = const(1000000.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(174; F174; Code[20]) { TableRelation = if ("Cond Decimal" = const(007.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(175; F175; Code[20]) { TableRelation = if ("Cond Decimal" = const(-0.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(176; F176; Code[20]) { TableRelation = if ("Cond Decimal" = const(100)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(177; F177; Code[20]) { TableRelation = if ("Cond Decimal" = const(00.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(178; F178; Code[20]) { TableRelation = if ("Cond Decimal" = const(12345678901234.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(179; F179; Code[20]) { TableRelation = if ("Cond Decimal" = const(-0.0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(180; F180; Code[20]) { TableRelation = if ("Cond Decimal" = filter(> 1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(181; F181; Code[20]) { TableRelation = if ("Cond Decimal" = filter(1.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(182; F182; Code[20]) { TableRelation = if ("Cond Decimal" = filter(1.5 | 2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(183; F183; Code[20]) { TableRelation = if ("Cond Decimal" = filter(007.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(184; F184; Code[20]) { TableRelation = if ("Cond Decimal" = filter(> - 1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(185; F185; Code[20]) { TableRelation = if ("Cond Decimal" = filter(1.0 .. 2.00)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(186; F186; Code[20]) { TableRelation = if ("Cond Decimal" = filter('1.5')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(187; F187; Code[20]) { TableRelation = if ("Cond Decimal" = filter(<1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(188; F188; Code[20]) { TableRelation = if ("Cond Decimal" = filter(>1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(189; F189; Code[20]) { TableRelation = if ("Cond Decimal" = filter(<=1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(190; F190; Code[20]) { TableRelation = if ("Cond Decimal" = filter(>=1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(191; F191; Code[20]) { TableRelation = if ("Cond Decimal" = filter(<>1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(192; F192; Code[20]) { TableRelation = if ("Cond Decimal" = filter(=1.5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(193; F193; Code[20]) { TableRelation = if ("Cond Decimal" = filter(1.5|9.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(194; F194; Code[20]) { TableRelation = if ("Cond Decimal" = filter(<>1.5&<>9.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(195; F195; Code[20]) { TableRelation = if ("Cond Decimal" = filter(1.5..9.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(196; F196; Code[20]) { TableRelation = if ("Cond Decimal" = filter(..9.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(197; F197; Code[20]) { TableRelation = if ("Cond Decimal" = filter(1.5..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(198; F198; Code[20]) { TableRelation = if ("Cond Decimal" = filter((1.5))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(199; F199; Code[20]) { TableRelation = if ("Cond Decimal" = filter(00.50)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(200; F200; Code[20]) { TableRelation = if ("Cond Decimal" = filter(-0.0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(201; F201; Code[20]) { TableRelation = if ("Cond Boolean" = const(true)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(202; F202; Code[20]) { TableRelation = if ("Cond Boolean" = const(false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(203; F203; Code[20]) { TableRelation = if ("Cond Boolean" = const(True)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(204; F204; Code[20]) { TableRelation = if ("Cond Boolean" = const(FALSE)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(205; F205; Code[20]) { TableRelation = if ("Cond Boolean" = const( true )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(206; F206; Code[20]) { TableRelation = if ("Cond Boolean" = filter(true)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(207; F207; Code[20]) { TableRelation = if ("Cond Boolean" = filter(false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(208; F208; Code[20]) { TableRelation = if ("Cond Boolean" = filter(True)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(209; F209; Code[20]) { TableRelation = if ("Cond Boolean" = filter(<> true)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(210; F210; Code[20]) { TableRelation = if ("Cond Boolean" = filter(true | false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(211; F211; Code[20]) { TableRelation = if ("Cond Boolean" = filter(1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(212; F212; Code[20]) { TableRelation = if ("Cond Boolean" = filter(<false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(213; F213; Code[20]) { TableRelation = if ("Cond Boolean" = filter(>false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(214; F214; Code[20]) { TableRelation = if ("Cond Boolean" = filter(<=false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(215; F215; Code[20]) { TableRelation = if ("Cond Boolean" = filter(>=false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(216; F216; Code[20]) { TableRelation = if ("Cond Boolean" = filter(<>false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(217; F217; Code[20]) { TableRelation = if ("Cond Boolean" = filter(=false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(218; F218; Code[20]) { TableRelation = if ("Cond Boolean" = filter(false|TRUE)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(219; F219; Code[20]) { TableRelation = if ("Cond Boolean" = filter(<>false&<>TRUE)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(220; F220; Code[20]) { TableRelation = if ("Cond Boolean" = filter(false..TRUE)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(221; F221; Code[20]) { TableRelation = if ("Cond Boolean" = filter(..TRUE)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(222; F222; Code[20]) { TableRelation = if ("Cond Boolean" = filter(false..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(223; F223; Code[20]) { TableRelation = if ("Cond Boolean" = filter((false))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(224; F224; Code[20]) { TableRelation = if ("Cond Boolean" = filter( FALSE )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(225; F225; Code[20]) { TableRelation = if ("Cond Boolean" = filter(0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(226; F226; Code[20]) { TableRelation = if ("Cond Code" = const('g1')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(227; F227; Code[20]) { TableRelation = if ("Cond Code" = const('')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(228; F228; Code[20]) { TableRelation = if ("Cond Code" = const()) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(229; F229; Code[20]) { TableRelation = if ("Cond Code" = const(' x ')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(230; F230; Code[20]) { TableRelation = if ("Cond Code" = const('O''B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(231; F231; Code[20]) { TableRelation = if ("Cond Code" = const('a|b')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(232; F232; Code[20]) { TableRelation = if ("Cond Code" = const('A B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(233; F233; Code[20]) { TableRelation = if ("Cond Code" = const('<>A')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(234; F234; Code[20]) { TableRelation = if ("Cond Code" = const('abcdefghijklmnopqrstuvwxyz0123456789')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(235; F235; Code[20]) { TableRelation = if ("Cond Code" = const( 'A' )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(236; F236; Code[20]) { TableRelation = if ("Cond Code" = const('*')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(237; F237; Code[20]) { TableRelation = if ("Cond Code" = const(' ')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(238; F238; Code[20]) { TableRelation = if ("Cond Code" = const(
 'x')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(239; F239; Code[20]) { TableRelation = if ("Cond Code" = const('ÄÖÜ é')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(240; F240; Code[20]) { TableRelation = if ("Cond Code" = filter('A'|'B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(241; F241; Code[20]) { TableRelation = if ("Cond Code" = filter('A' | 'B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(242; F242; Code[20]) { TableRelation = if ("Cond Code" = filter(<>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(243; F243; Code[20]) { TableRelation = if ("Cond Code" = filter(<> '')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(244; F244; Code[20]) { TableRelation = if ("Cond Code" = filter('<>X')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(245; F245; Code[20]) { TableRelation = if ("Cond Code" = filter('A*')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(246; F246; Code[20]) { TableRelation = if ("Cond Code" = filter('A B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(247; F247; Code[20]) { TableRelation = if ("Cond Code" = filter('A'..'C')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(248; F248; Code[20]) { TableRelation = if ("Cond Code" = filter('a b' | 'c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(249; F249; Code[20]) { TableRelation = if ("Cond Code" = filter(<>'A' & <>'B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(250; F250; Code[20]) { TableRelation = if ("Cond Code" = filter('')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(251; F251; Code[20]) { TableRelation = if ("Cond Code" = filter('O''B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(252; F252; Code[20]) { TableRelation = if ("Cond Code" = filter('A|B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(253; F253; Code[20]) { TableRelation = if ("Cond Code" = filter('>5')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(254; F254; Code[20]) { TableRelation = if ("Cond Code" = filter(<> 'A B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(255; F255; Code[20]) { TableRelation = if ("Cond Code" = filter(' x ')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(256; F256; Code[20]) { TableRelation = if ("Cond Code" = filter('abcdefghijklmnopqrstuvwxyz0123456789')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(257; F257; Code[20]) { TableRelation = if ("Cond Code" = filter('aaaaaaaaaaaaaaaaaaaa'|'bbbbbbbbbbbbbbbbbbbb')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(258; F258; Code[20]) { TableRelation = if ("Cond Code" = filter('A | B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(259; F259; Code[20]) { TableRelation = if ("Cond Code" = filter('<> X')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(260; F260; Code[20]) { TableRelation = if ("Cond Code" = filter(<> '' & <> 'X')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(261; F261; Code[20]) { TableRelation = if ("Cond Code" = filter('a' | '')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(262; F262; Code[20]) { TableRelation = if ("Cond Code" = filter('x''y'|'z')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(263; F263; Code[20]) { TableRelation = if ("Cond Code" = filter(<>'>5')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(264; F264; Code[20]) { TableRelation = if ("Cond Code" = filter('A' .. )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(265; F265; Code[20]) { TableRelation = if ("Cond Code" = filter( .. 'C')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(266; F266; Code[20]) { TableRelation = if ("Cond Code" = filter( 'A' )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(267; F267; Code[20]) { TableRelation = if ("Cond Code" = filter(<>'a b'&<>'c d')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(268; F268; Code[20]) { TableRelation = if ("Cond Code" = filter(>='A' & <='C')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(269; F269; Code[20]) { TableRelation = if ("Cond Code" = filter('%1')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(270; F270; Code[20]) { TableRelation = if ("Cond Code" = filter('A&B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(271; F271; Code[20]) { TableRelation = if ("Cond Code" = filter('(A)')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(272; F272; Code[20]) { TableRelation = if ("Cond Code" = filter('@a*')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(273; F273; Code[20]) { TableRelation = if ("Cond Code" = filter('A?')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(274; F274; Code[20]) { TableRelation = if ("Cond Code" = filter(' ')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(275; F275; Code[20]) { TableRelation = if ("Cond Code" = filter(<'a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(276; F276; Code[20]) { TableRelation = if ("Cond Code" = filter(>'a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(277; F277; Code[20]) { TableRelation = if ("Cond Code" = filter(<='a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(278; F278; Code[20]) { TableRelation = if ("Cond Code" = filter(>='a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(279; F279; Code[20]) { TableRelation = if ("Cond Code" = filter(<>'a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(280; F280; Code[20]) { TableRelation = if ("Cond Code" = filter(='a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(281; F281; Code[20]) { TableRelation = if ("Cond Code" = filter('a'|'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(282; F282; Code[20]) { TableRelation = if ("Cond Code" = filter(<>'a'&<>'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(283; F283; Code[20]) { TableRelation = if ("Cond Code" = filter('a'..'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(284; F284; Code[20]) { TableRelation = if ("Cond Code" = filter(..'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(285; F285; Code[20]) { TableRelation = if ("Cond Code" = filter('a'..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(286; F286; Code[20]) { TableRelation = if ("Cond Code" = filter(('a'))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(287; F287; Code[20]) { TableRelation = if ("Cond Code" = filter('a'
 | 'b')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(288; F288; Code[20]) { TableRelation = if ("Cond Code" = filter('A'''|'B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(289; F289; Code[20]) { TableRelation = if ("Cond Code" = filter('a'|'b'|'c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(290; F290; Code[20]) { TableRelation = if ("Cond Code" = filter('ÄÖÜ é')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(291; F291; Code[20]) { TableRelation = if ("Cond Text" = const('AbC d')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(292; F292; Code[20]) { TableRelation = if ("Cond Text" = const('')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(293; F293; Code[20]) { TableRelation = if ("Cond Text" = const('abcdefghijklmnopqrst')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(294; F294; Code[20]) { TableRelation = if ("Cond Text" = const()) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(295; F295; Code[20]) { TableRelation = if ("Cond Text" = filter(<> 'x y')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(296; F296; Code[20]) { TableRelation = if ("Cond Text" = filter('a  b')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(297; F297; Code[20]) { TableRelation = if ("Cond Text" = filter(<>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(298; F298; Code[20]) { TableRelation = if ("Cond Text" = filter(<'a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(299; F299; Code[20]) { TableRelation = if ("Cond Text" = filter(>'a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(300; F300; Code[20]) { TableRelation = if ("Cond Text" = filter(<='a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(301; F301; Code[20]) { TableRelation = if ("Cond Text" = filter(>='a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(302; F302; Code[20]) { TableRelation = if ("Cond Text" = filter(<>'a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(303; F303; Code[20]) { TableRelation = if ("Cond Text" = filter(='a')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(304; F304; Code[20]) { TableRelation = if ("Cond Text" = filter('a'|'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(305; F305; Code[20]) { TableRelation = if ("Cond Text" = filter(<>'a'&<>'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(306; F306; Code[20]) { TableRelation = if ("Cond Text" = filter('a'..'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(307; F307; Code[20]) { TableRelation = if ("Cond Text" = filter(..'b c')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(308; F308; Code[20]) { TableRelation = if ("Cond Text" = filter('a'..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(309; F309; Code[20]) { TableRelation = if ("Cond Text" = filter(('a'))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(310; F310; Code[20]) { TableRelation = if ("Cond Text" = filter('a&b'|'c d')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(311; F311; Code[20]) { TableRelation = if ("Cond Option" = const(A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(312; F312; Code[20]) { TableRelation = if ("Cond Option" = const("B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(313; F313; Code[20]) { TableRelation = if ("Cond Option" = const(" ")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(314; F314; Code[20]) { TableRelation = if ("Cond Option" = const(a)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(315; F315; Code[20]) { TableRelation = if ("Cond Option" = const(1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(316; F316; Code[20]) { TableRelation = if ("Cond Option" = const(2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(317; F317; Code[20]) { TableRelation = if ("Cond Option" = filter(A|"B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(318; F318; Code[20]) { TableRelation = if ("Cond Option" = filter(<> A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(319; F319; Code[20]) { TableRelation = if ("Cond Option" = filter(<>"B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(320; F320; Code[20]) { TableRelation = if ("Cond Option" = filter(A ..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(321; F321; Code[20]) { TableRelation = if ("Cond Option" = filter(.. A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(322; F322; Code[20]) { TableRelation = if ("Cond Option" = filter(> " " & < "B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(323; F323; Code[20]) { TableRelation = if ("Cond Option" = filter(A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(324; F324; Code[20]) { TableRelation = if ("Cond Option" = filter(<> " ")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(325; F325; Code[20]) { TableRelation = if ("Cond Option" = filter(A|<>"B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(326; F326; Code[20]) { TableRelation = if ("Cond Option" = filter(A .. "B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(327; F327; Code[20]) { TableRelation = if ("Cond Option" = filter(0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(328; F328; Code[20]) { TableRelation = if ("Cond Option" = filter(1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(329; F329; Code[20]) { TableRelation = if ("Cond Option" = filter('A')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(330; F330; Code[20]) { TableRelation = if ("Cond Option" = filter(<A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(331; F331; Code[20]) { TableRelation = if ("Cond Option" = filter(>A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(332; F332; Code[20]) { TableRelation = if ("Cond Option" = filter(<=A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(333; F333; Code[20]) { TableRelation = if ("Cond Option" = filter(>=A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(334; F334; Code[20]) { TableRelation = if ("Cond Option" = filter(<>A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(335; F335; Code[20]) { TableRelation = if ("Cond Option" = filter(=A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(336; F336; Code[20]) { TableRelation = if ("Cond Option" = filter(<>A&<>"B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(337; F337; Code[20]) { TableRelation = if ("Cond Option" = filter(A.."B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(338; F338; Code[20]) { TableRelation = if ("Cond Option" = filter(.."B C")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(339; F339; Code[20]) { TableRelation = if ("Cond Option" = filter(A..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(340; F340; Code[20]) { TableRelation = if ("Cond Option" = filter((A))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(341; F341; Code[20]) { TableRelation = if ("Cond Option" = filter("B C"|"A")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(342; F342; Code[20]) { TableRelation = if ("Cond Option" = filter(2)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(343; F343; Code[20]) { TableRelation = if ("Cond Option" = filter(<>1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(344; F344; Code[20]) { TableRelation = if ("Cond Enum" = const(Light)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(345; F345; Code[20]) { TableRelation = if ("Cond Enum" = const("Very Dark")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(346; F346; Code[20]) { TableRelation = if ("Cond Enum" = filter(Light | "Very Dark")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(347; F347; Code[20]) { TableRelation = if ("Cond Enum" = filter(<> Light)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(348; F348; Code[20]) { TableRelation = if ("Cond Enum" = filter(Light ..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(349; F349; Code[20]) { TableRelation = if ("Cond Enum" = filter(Light|"Very Dark"|Light)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(350; F350; Code[20]) { TableRelation = if ("Cond Enum" = filter(>Light & <"Very Dark")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(351; F351; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = const(Low)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(352; F352; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = const("Very High")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(353; F353; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(Low | "Very High")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(354; F354; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(<> Low)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(355; F355; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(Mid ..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(356; F356; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(<Mid)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(357; F357; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(>Mid)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(358; F358; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(<=Mid)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(359; F359; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(>=Mid)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(360; F360; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(<>Mid)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(361; F361; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(=Mid)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(362; F362; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(Mid|"Very High")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(363; F363; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(<>Mid&<>"Very High")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(364; F364; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(Mid.."Very High")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(365; F365; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(.."Very High")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(366; F366; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter(Mid..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(367; F367; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter((Mid))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(368; F368; Code[20]) { TableRelation = if ("Cond Date" = const(0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(369; F369; Code[20]) { TableRelation = if ("Cond Date" = filter(<> 0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(370; F370; Code[20]) { TableRelation = if ("Cond Date" = filter(0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(371; F371; Code[20]) { TableRelation = if ("Cond Date" = filter(> 0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(372; F372; Code[20]) { TableRelation = if ("Cond Date" = filter(0D .. )) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(373; F373; Code[20]) { TableRelation = if ("Cond Date" = filter(<0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(374; F374; Code[20]) { TableRelation = if ("Cond Date" = filter(>0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(375; F375; Code[20]) { TableRelation = if ("Cond Date" = filter(<=0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(376; F376; Code[20]) { TableRelation = if ("Cond Date" = filter(>=0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(377; F377; Code[20]) { TableRelation = if ("Cond Date" = filter(<>0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(378; F378; Code[20]) { TableRelation = if ("Cond Date" = filter(=0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(379; F379; Code[20]) { TableRelation = if ("Cond Date" = filter(0D|0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(380; F380; Code[20]) { TableRelation = if ("Cond Date" = filter(<>0D&<>0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(381; F381; Code[20]) { TableRelation = if ("Cond Date" = filter(0D..0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(382; F382; Code[20]) { TableRelation = if ("Cond Date" = filter(..0D)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(383; F383; Code[20]) { TableRelation = if ("Cond Date" = filter(0D..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(384; F384; Code[20]) { TableRelation = if ("Cond Date" = filter((0D))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(385; F385; Code[20]) { TableRelation = if ("Cond Time" = const(0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(386; F386; Code[20]) { TableRelation = if ("Cond Time" = filter(<> 0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(387; F387; Code[20]) { TableRelation = if ("Cond Time" = filter(0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(388; F388; Code[20]) { TableRelation = if ("Cond Time" = filter(> 0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(389; F389; Code[20]) { TableRelation = if ("Cond Time" = filter(<0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(390; F390; Code[20]) { TableRelation = if ("Cond Time" = filter(>0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(391; F391; Code[20]) { TableRelation = if ("Cond Time" = filter(<=0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(392; F392; Code[20]) { TableRelation = if ("Cond Time" = filter(>=0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(393; F393; Code[20]) { TableRelation = if ("Cond Time" = filter(<>0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(394; F394; Code[20]) { TableRelation = if ("Cond Time" = filter(=0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(395; F395; Code[20]) { TableRelation = if ("Cond Time" = filter(0T|0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(396; F396; Code[20]) { TableRelation = if ("Cond Time" = filter(<>0T&<>0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(397; F397; Code[20]) { TableRelation = if ("Cond Time" = filter(0T..0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(398; F398; Code[20]) { TableRelation = if ("Cond Time" = filter(..0T)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(399; F399; Code[20]) { TableRelation = if ("Cond Time" = filter(0T..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(400; F400; Code[20]) { TableRelation = if ("Cond Time" = filter((0T))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(401; F401; Code[20]) { TableRelation = if ("Cond DateTime" = const(0DT)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(402; F402; Code[20]) { TableRelation = if ("Cond Guid" = const('{00000000-0000-0000-0000-000000000001}')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(403; F403; Code[20]) { TableRelation = if ("Cond Guid" = const('')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(404; F404; Code[20]) { TableRelation = if ("Cond Guid" = filter(<> '')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(405; F405; Code[20]) { TableRelation = if ("Cond Guid" = filter('{00000000-0000-0000-0000-000000000001}')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(406; F406; Code[20]) { TableRelation = if ("Cond Guid" = filter(<'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(407; F407; Code[20]) { TableRelation = if ("Cond Guid" = filter(>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(408; F408; Code[20]) { TableRelation = if ("Cond Guid" = filter(<='')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(409; F409; Code[20]) { TableRelation = if ("Cond Guid" = filter(>='')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(410; F410; Code[20]) { TableRelation = if ("Cond Guid" = filter(<>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(411; F411; Code[20]) { TableRelation = if ("Cond Guid" = filter(='')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(412; F412; Code[20]) { TableRelation = if ("Cond Guid" = filter(''|'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(413; F413; Code[20]) { TableRelation = if ("Cond Guid" = filter(<>''&<>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(414; F414; Code[20]) { TableRelation = if ("Cond Guid" = filter(''..'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(415; F415; Code[20]) { TableRelation = if ("Cond Guid" = filter(..'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(416; F416; Code[20]) { TableRelation = if ("Cond Guid" = filter(''..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(417; F417; Code[20]) { TableRelation = if ("Cond Guid" = filter((''))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(418; F418; Code[20]) { TableRelation = if ("Cond Duration" = filter(> 5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(419; F419; Code[20]) { TableRelation = if ("Cond Duration" = filter(<1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(420; F420; Code[20]) { TableRelation = if ("Cond Duration" = filter(>1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(421; F421; Code[20]) { TableRelation = if ("Cond Duration" = filter(<=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(422; F422; Code[20]) { TableRelation = if ("Cond Duration" = filter(>=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(423; F423; Code[20]) { TableRelation = if ("Cond Duration" = filter(<>1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(424; F424; Code[20]) { TableRelation = if ("Cond Duration" = filter(=1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(425; F425; Code[20]) { TableRelation = if ("Cond Duration" = filter(1|9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(426; F426; Code[20]) { TableRelation = if ("Cond Duration" = filter(<>1&<>9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(427; F427; Code[20]) { TableRelation = if ("Cond Duration" = filter(1..9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(428; F428; Code[20]) { TableRelation = if ("Cond Duration" = filter(..9)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(429; F429; Code[20]) { TableRelation = if ("Cond Duration" = filter(1..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(430; F430; Code[20]) { TableRelation = if ("Cond Duration" = filter((1))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(431; F431; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(<> '')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(432; F432; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(<'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(433; F433; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(434; F434; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(<='')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(435; F435; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(>='')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(436; F436; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(<>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(437; F437; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(='')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(438; F438; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(''|'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(439; F439; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(<>''&<>'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(440; F440; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(''..'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(441; F441; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(..'')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(442; F442; Code[20]) { TableRelation = if ("Cond DateFormula" = filter(''..)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(443; F443; Code[20]) { TableRelation = if ("Cond DateFormula" = filter((''))) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(444; F444; Code[20]) { TableRelation = if ("Cond FlowFieldInteger" = const(1)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(445; F445; Code[20]) { TableRelation = if ("Cond FlowFieldInteger" = const(0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(446; F446; Code[20]) { TableRelation = if ("Cond FlowFieldInteger" = filter(<> 0)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(447; F447; Code[20]) { TableRelation = if ("Cond FlowFieldInteger" = filter(1 .. 3)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(448; F448; Code[20]) { TableRelation = if ("Cond FlowFieldBoolean" = const(true)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(449; F449; Code[20]) { TableRelation = if ("Cond FlowFieldBoolean" = const(false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(450; F450; Code[20]) { TableRelation = if ("Cond FlowFieldBoolean" = filter(true)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(451; F451; Code[20]) { TableRelation = if ("Cond FlowFieldBoolean" = filter(false)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(452; F452; Code[20]) { TableRelation = if ("Cond FlowFilter" = const('T')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(453; F453; Code[20]) { TableRelation = if ("Cond FlowFilter" = const('')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(454; F454; Code[20]) { TableRelation = if ("Cond FlowFilter" = filter(<> 'T')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(455; F455; Code[20]) { TableRelation = if ("Cond FlowFilter" = filter('A'|'B')) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(900; F900; Code[20]) { TableRelation = if ("Cond Integer" = const(Database::"ALT Relation Parent B")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(901; F901; Code[20]) { TableRelation = if ("Cond Integer" = filter(Database::"ALT Relation Parent B")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(902; F902; Code[20]) { TableRelation = if ("Cond Option" = const("Cond Option"::A)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(903; F903; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = const("REL Meta Value Gap"::Mid)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(904; F904; Code[20]) { TableRelation = if ("Cond EnumWithGaps" = filter("REL Meta Value Gap"::Mid | "REL Meta Value Gap"::Low)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(905; F905; Code[20]) { TableRelation = if ("Cond Integer" = const(Page::"REL Meta Value Page")) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(910; F910; Code[20]) { TableRelation = if ("Cond Code" = filter('a' | 'b'), "Cond Integer" = filter(<> 007), "Cond Boolean" = const(true)) "ALT Relation Parent" else if ("Cond Decimal" = const(1.50)) "ALT Relation Parent B"; }
        field(911; F911; Code[20]) { TableRelation = if ("Cond Integer" = CONST(5)) "ALT Relation Parent"; }
        field(912; F912; Code[20]) { TableRelation = IF ("Cond Integer" = FILTER(<> 5)) "ALT Relation Parent"; }
        field(913; F913; Code[20]) { TableRelation = if ("Cond Code" = const('x')) "ALT Relation Parent" where(Code = filter(<> 'z')) else "ALT Relation Parent B"; }
        field(914; F914; Code[20]) { TableRelation = if ("Cond Code" = filter('x')) "ALT Relation Parent" where(Code = field("Cond Code")); }
        field(915; F915; Code[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 73941 "REL Meta Value Count"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Line; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

enum 73940 "REL Meta Value Seq"
{
    value(0; Light) { }
    value(1; "Very Dark") { }
}

enum 73941 "REL Meta Value Gap"
{
    value(0; Low) { }
    value(5; Mid) { }
    value(9; "Very High") { }
}

page 73940 "REL Meta Value Page"
{
    SourceTable = "REL Meta Value Line";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}

tableextension 73940 "REL Meta Value Line Ext" extends "REL Meta Value Line"
{
    fields
    {
        field(920; F920; Code[20]) { TableRelation = if ("Cond Integer" = const(5)) "ALT Relation Parent" else "ALT Relation Parent B"; }
        field(921; F921; Code[20]) { TableRelation = if ("Cond Code" = filter(<> 'y')) "ALT Relation Parent"; }
        modify(F915)
        {
            TableRelation = if ("Cond Integer" = const(007)) "ALT Relation Parent" else if ("Cond Boolean" = filter(TRUE)) "ALT Relation Parent B";
        }
    }
}
