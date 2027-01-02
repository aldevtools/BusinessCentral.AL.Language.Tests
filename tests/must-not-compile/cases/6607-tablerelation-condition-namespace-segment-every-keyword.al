// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, 'field' expected
// @expect AL0292 | 'FIELD', 'CONST' or 'FILTER' keyword is expected.
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0149 | There is an 'ELSE' statement without an 'IF' in property TableRelation
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, 'field' expected
// @expect AL0292 | 'FIELD', 'CONST' or 'FILTER' keyword is expected.
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, 'field' expected
// @expect AL0292 | 'FIELD', 'CONST' or 'FILTER' keyword is expected.
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0149 | There is an 'ELSE' statement without an 'IF' in property TableRelation
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '(' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, 'field' expected
// @expect AL0292 | 'FIELD', 'CONST' or 'FILTER' keyword is expected.
// @expect AL0104 | Syntax error, ')' expected
// al-runner issue 13049: a namespace segment named, unquoted, by a word the AL compiler does not take as a name there: the table of a TableRelation behind a condition or else. One object per word and place, each gives first the diagnostic it gives alone; quoted, each compiles.
table 50000 "U 50000" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Ascending."T 50000"; } } }
table 50001 "U 50001" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Const.Kz50001."T 50001"; } } }
table 50002 "U 50002" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50002.Descending.Kz50002."T 50002"; } } }
table 50003 "U 50003" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50003.Else."T 50003"; } } }
table 50004 "U 50004" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Exist."T 50004"; } } }
table 50005 "U 50005" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) False.Kz50005."T 50005"; } } }
table 50006 "U 50006" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50006.If.Kz50006."T 50006"; } } }
table 50007 "U 50007" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50007.Lookup."T 50007"; } } }
table 50008 "U 50008" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Pageextension."T 50008"; } } }
table 50009 "U 50009" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Profileextension.Kz50009."T 50009"; } } }
table 50010 "U 50010" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50010.Sorting.Kz50010."T 50010"; } } }
table 50011 "U 50011" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50011.Tableextension."T 50011"; } } }
table 50012 "U 50012" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) True."T 50012"; } } }
table 50013 "U 50013" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Upperlimit.Kz50013."T 50013"; } } }
table 50014 "U 50014" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50014.Where.Kz50014."T 50014"; } } }
table 50015 "U 50015" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Ascending.Kz50015."T 50015"; } } }
table 50016 "U 50016" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50016.Const.Kz50016."T 50016"; } } }
table 50017 "U 50017" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50017.Descending."T 50017"; } } }
table 50018 "U 50018" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Else."T 50018"; } } }
table 50019 "U 50019" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Exist.Kz50019."T 50019"; } } }
table 50020 "U 50020" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50020.False.Kz50020."T 50020"; } } }
table 50021 "U 50021" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50021.If."T 50021"; } } }
table 50022 "U 50022" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Lookup."T 50022"; } } }
table 50023 "U 50023" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Pageextension.Kz50023."T 50023"; } } }
table 50024 "U 50024" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50024.Profileextension.Kz50024."T 50024"; } } }
table 50025 "U 50025" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50025.Sorting."T 50025"; } } }
table 50026 "U 50026" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Tableextension."T 50026"; } } }
table 50027 "U 50027" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else True.Kz50027."T 50027"; } } }
table 50028 "U 50028" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50028.Upperlimit.Kz50028."T 50028"; } } }
table 50029 "U 50029" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else Kx50029.Where."T 50029"; } } }
table 50030 "U 50030" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50030.Ascending.Kz50030."T 50030"; } } }
table 50031 "U 50031" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50031.Const."T 50031"; } } }
table 50032 "U 50032" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Descending."T 50032"; } } }
table 50033 "U 50033" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Else.Kz50033."T 50033"; } } }
table 50034 "U 50034" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50034.Exist.Kz50034."T 50034"; } } }
table 50035 "U 50035" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50035.False."T 50035"; } } }
table 50036 "U 50036" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) If."T 50036"; } } }
table 50037 "U 50037" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Lookup.Kz50037."T 50037"; } } }
table 50038 "U 50038" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50038.Pageextension.Kz50038."T 50038"; } } }
table 50039 "U 50039" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50039.Profileextension."T 50039"; } } }
table 50040 "U 50040" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Sorting."T 50040"; } } }
table 50041 "U 50041" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Tableextension.Kz50041."T 50041"; } } }
table 50042 "U 50042" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50042.True.Kz50042."T 50042"; } } }
table 50043 "U 50043" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Kx50043.Upperlimit."T 50043"; } } }
table 50044 "U 50044" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kfoo."T 0" else if ("No." = const('B')) Where."T 50044"; } } }
table 50045 "U 50045" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50045.Ascending."T 50045"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50046 "U 50046" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Const."T 50046"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50047 "U 50047" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Descending.Kz50047."T 50047"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50048 "U 50048" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50048.Else.Kz50048."T 50048"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50049 "U 50049" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50049.Exist."T 50049"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50050 "U 50050" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) False."T 50050"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50051 "U 50051" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) If.Kz50051."T 50051"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50052 "U 50052" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50052.Lookup.Kz50052."T 50052"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50053 "U 50053" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50053.Pageextension."T 50053"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50054 "U 50054" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Profileextension."T 50054"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50055 "U 50055" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Sorting.Kz50055."T 50055"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50056 "U 50056" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50056.Tableextension.Kz50056."T 50056"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50057 "U 50057" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Kx50057.True."T 50057"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50058 "U 50058" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Upperlimit."T 50058"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
table 50059 "U 50059" { fields { field(1; "No."; Code[20]) { } field(2; B; Code[20]) { TableRelation = if ("No." = const('A')) Where.Kz50059."T 50059"."No." where("No." = const('B')) else Kfoo."T 0"; } } }
