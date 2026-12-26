// @expect AL0107 | Syntax error, identifier expected
// @expect AL0224 | Expression expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0224 | Expression expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '[' expected
// @expect AL0224 | Expression expected
// @expect AL0104 | Syntax error, ']' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0224 | Expression expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0224 | Expression expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0162 | '' is not a valid trigger
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, 'begin' expected
// @expect AL0104 | Syntax error, 'end' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0224 | Expression expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0224 | Expression expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0224 | Expression expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A member after `.` and a name after `::` that is a word the AL compiler rejects, unquoted, in the Visible of a page extension's modify of the targets that case 6321 does not have, three words for each (al-runner issue 8650): target systempart, target repeater, target cuegroup, target grid, target fixed, target actionref, target unknown.
// One object per word and place, on a line of its own. Each gives the diagnostic it gives alone; the others are the compiler's recovery. Quoted, each name compiles.
// Measured with the AL compilers 16.2, 17.0 and 18.1 on the symbols of BC 27, 28 and 29: the same diagnostics on each; the text recorded is what the three have in common.
table 50100 "MNC KW K" { fields { field(1; "No."; Code[20]) { } field(11; "And"; Integer) { } field(12; "Asserterror"; Integer) { } field(13; "Begin"; Integer) { } field(14; "Case"; Integer) { } field(15; "Div"; Integer) { } field(16; "Do"; Integer) { } field(17; "Downto"; Integer) { } field(18; "Else"; Integer) { } field(19; "End"; Integer) { } field(20; "Event"; Integer) { } field(21; "Exit"; Integer) { } field(22; "False"; Integer) { } field(23; "For"; Integer) { } field(24; "Foreach"; Integer) { } field(25; "If"; Integer) { } field(26; "In"; Integer) { } field(27; "Mod"; Integer) { } field(28; "Not"; Integer) { } field(29; "Of"; Integer) { } field(30; "Or"; Integer) { } field(31; "Procedure"; Integer) { } field(32; "Repeat"; Integer) { } field(33; "Then"; Integer) { } field(34; "This"; Integer) { } field(35; "To"; Integer) { } field(36; "Trigger"; Integer) { } field(37; "True"; Integer) { } field(38; "Until"; Integer) { } field(39; "Var"; Integer) { } field(40; "While"; Integer) { } field(41; "With"; Integer) { } field(42; "Xor"; Integer) { } field(3; Opt; Option) { OptionMembers = Zero,"And","Asserterror","Begin","Case","Div","Do","Downto","Else","End","Event","Exit","False","For","Foreach","If","In","Mod","Not","Of","Or","Procedure","Repeat","Then","This","To","Trigger","True","Until","Var","While","With","Xor"; } } keys { key(PK; "No.") { } } }
page 50103 "MNC KW P2" { SourceTable = "MNC KW K"; layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { } } cuegroup(Cues) { field(Opt; Rec.Opt) { } } grid(Gr) { field(No2; Rec."No.") { } } fixed(Fx) { group(FG) { field(No3; Rec."No.") { } } } } area(FactBoxes) { systempart(Notes; Notes) { } } } actions { area(Processing) { action(Act) { } } area(Promoted) { actionref(ActRef; Act) { } } } }
pageextension 50400 "MNC KW 50400" extends "MNC KW P2" { layout { modify(Notes) { Visible = Rec.And > 0; } } }
pageextension 50401 "MNC KW 50401" extends "MNC KW P2" { layout { modify(Notes) { Visible = Rec.Asserterror > 0; } } }
pageextension 50402 "MNC KW 50402" extends "MNC KW P2" { layout { modify(Notes) { Visible = Rec.Begin > 0; } } }
pageextension 50403 "MNC KW 50403" extends "MNC KW P2" { layout { modify(Notes) { Visible = Rec.Opt = Rec.Opt::Case; } } }
pageextension 50404 "MNC KW 50404" extends "MNC KW P2" { layout { modify(Notes) { Visible = Rec.Opt = Rec.Opt::Div; } } }
pageextension 50405 "MNC KW 50405" extends "MNC KW P2" { layout { modify(Notes) { Visible = Rec.Opt = Rec.Opt::Do; } } }
pageextension 50406 "MNC KW 50406" extends "MNC KW P2" { layout { modify(Rows) { Visible = Rec.Downto > 0; } } }
pageextension 50407 "MNC KW 50407" extends "MNC KW P2" { layout { modify(Rows) { Visible = Rec.Else > 0; } } }
pageextension 50408 "MNC KW 50408" extends "MNC KW P2" { layout { modify(Rows) { Visible = Rec.End > 0; } } }
pageextension 50409 "MNC KW 50409" extends "MNC KW P2" { layout { modify(Rows) { Visible = Rec.Opt = Rec.Opt::Event; } } }
pageextension 50410 "MNC KW 50410" extends "MNC KW P2" { layout { modify(Rows) { Visible = Rec.Opt = Rec.Opt::Exit; } } }
pageextension 50411 "MNC KW 50411" extends "MNC KW P2" { layout { modify(Rows) { Visible = Rec.Opt = Rec.Opt::False; } } }
pageextension 50412 "MNC KW 50412" extends "MNC KW P2" { layout { modify(Cues) { Visible = Rec.For > 0; } } }
pageextension 50413 "MNC KW 50413" extends "MNC KW P2" { layout { modify(Cues) { Visible = Rec.Foreach > 0; } } }
pageextension 50414 "MNC KW 50414" extends "MNC KW P2" { layout { modify(Cues) { Visible = Rec.If > 0; } } }
pageextension 50415 "MNC KW 50415" extends "MNC KW P2" { layout { modify(Cues) { Visible = Rec.Opt = Rec.Opt::In; } } }
pageextension 50416 "MNC KW 50416" extends "MNC KW P2" { layout { modify(Cues) { Visible = Rec.Opt = Rec.Opt::Mod; } } }
pageextension 50417 "MNC KW 50417" extends "MNC KW P2" { layout { modify(Cues) { Visible = Rec.Opt = Rec.Opt::Not; } } }
pageextension 50418 "MNC KW 50418" extends "MNC KW P2" { layout { modify(Gr) { Visible = Rec.Of > 0; } } }
pageextension 50419 "MNC KW 50419" extends "MNC KW P2" { layout { modify(Gr) { Visible = Rec.Or > 0; } } }
pageextension 50420 "MNC KW 50420" extends "MNC KW P2" { layout { modify(Gr) { Visible = Rec.Procedure > 0; } } }
pageextension 50421 "MNC KW 50421" extends "MNC KW P2" { layout { modify(Gr) { Visible = Rec.Opt = Rec.Opt::Repeat; } } }
pageextension 50422 "MNC KW 50422" extends "MNC KW P2" { layout { modify(Gr) { Visible = Rec.Opt = Rec.Opt::Then; } } }
pageextension 50423 "MNC KW 50423" extends "MNC KW P2" { layout { modify(Gr) { Visible = Rec.Opt = Rec.Opt::This; } } }
pageextension 50424 "MNC KW 50424" extends "MNC KW P2" { layout { modify(Fx) { Visible = Rec.To > 0; } } }
pageextension 50425 "MNC KW 50425" extends "MNC KW P2" { layout { modify(Fx) { Visible = Rec.Trigger > 0; } } }
pageextension 50426 "MNC KW 50426" extends "MNC KW P2" { layout { modify(Fx) { Visible = Rec.True > 0; } } }
pageextension 50427 "MNC KW 50427" extends "MNC KW P2" { layout { modify(Fx) { Visible = Rec.Opt = Rec.Opt::Until; } } }
pageextension 50428 "MNC KW 50428" extends "MNC KW P2" { layout { modify(Fx) { Visible = Rec.Opt = Rec.Opt::Var; } } }
pageextension 50429 "MNC KW 50429" extends "MNC KW P2" { layout { modify(Fx) { Visible = Rec.Opt = Rec.Opt::While; } } }
pageextension 50430 "MNC KW 50430" extends "MNC KW P2" { actions { modify(ActRef) { Visible = Rec.With > 0; } } }
pageextension 50431 "MNC KW 50431" extends "MNC KW P2" { actions { modify(ActRef) { Visible = Rec.Xor > 0; } } }
pageextension 50432 "MNC KW 50432" extends "MNC KW P2" { actions { modify(ActRef) { Visible = Rec.And > 0; } } }
pageextension 50433 "MNC KW 50433" extends "MNC KW P2" { actions { modify(ActRef) { Visible = Rec.Opt = Rec.Opt::Asserterror; } } }
pageextension 50434 "MNC KW 50434" extends "MNC KW P2" { actions { modify(ActRef) { Visible = Rec.Opt = Rec.Opt::Begin; } } }
pageextension 50435 "MNC KW 50435" extends "MNC KW P2" { actions { modify(ActRef) { Visible = Rec.Opt = Rec.Opt::Case; } } }
pageextension 50436 "MNC KW 50436" extends "MNC KW P2" { layout { modify(NoSuch) { Visible = Rec.Div > 0; } } }
pageextension 50437 "MNC KW 50437" extends "MNC KW P2" { layout { modify(NoSuch) { Visible = Rec.Do > 0; } } }
pageextension 50438 "MNC KW 50438" extends "MNC KW P2" { layout { modify(NoSuch) { Visible = Rec.Downto > 0; } } }
pageextension 50439 "MNC KW 50439" extends "MNC KW P2" { layout { modify(NoSuch) { Visible = Rec.Opt = Rec.Opt::Else; } } }
pageextension 50440 "MNC KW 50440" extends "MNC KW P2" { layout { modify(NoSuch) { Visible = Rec.Opt = Rec.Opt::End; } } }
pageextension 50441 "MNC KW 50441" extends "MNC KW P2" { layout { modify(NoSuch) { Visible = Rec.Opt = Rec.Opt::Event; } } }
