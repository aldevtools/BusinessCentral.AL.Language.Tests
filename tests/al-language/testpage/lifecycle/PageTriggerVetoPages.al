// C=Card L=List S=ListPart; U=unnamed trigger, N=named, X=trigger only in the extension; 0/1=DelayedInsert off/on
page 81900 "PTA V4 CU0"
{
    PageType = Card; SourceTable = "PTA V4 Row";
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81901 "PTA V4 CU1"
{
    PageType = Card; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81902 "PTA V4 LU0"
{
    PageType = List; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81903 "PTA V4 LU1"
{
    PageType = List; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81904 "PTA V4 CN0"
{
    PageType = Card; SourceTable = "PTA V4 Row";
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81905 "PTA V4 CN1"
{
    PageType = Card; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81906 "PTA V4 LN0"
{
    PageType = List; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81907 "PTA V4 LN1"
{
    PageType = List; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81908 "PTA V4 CX0"
{
    PageType = Card; SourceTable = "PTA V4 Row";
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81909 "PTA V4 CX1"
{
    PageType = Card; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81910 "PTA V4 LX0"
{
    PageType = List; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81911 "PTA V4 LX1"
{
    PageType = List; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81912 "PTA V4 SN0"
{
    PageType = ListPart; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    var S: Codeunit "PTA V4 State";
}
page 81913 "PTA V4 SN1"
{
    PageType = ListPart; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    var S: Codeunit "PTA V4 State";
}
page 81914 "PTA V4 SX0"
{
    PageType = ListPart; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    var S: Codeunit "PTA V4 State";
}
page 81915 "PTA V4 SX1"
{
    PageType = ListPart; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    var S: Codeunit "PTA V4 State";
}
page 81916 "PTA V4 PN0"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SN0") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81917 "PTA V4 PN1"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SN1") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81918 "PTA V4 PX0"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SX0") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 81919 "PTA V4 PX1"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SX1") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 81950 "PTA V4 CX0 X" extends "PTA V4 CX0"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 81951 "PTA V4 CX1 X" extends "PTA V4 CX1"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 81952 "PTA V4 LX0 X" extends "PTA V4 LX0"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 81953 "PTA V4 LX1 X" extends "PTA V4 LX1"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 81954 "PTA V4 SX0 X" extends "PTA V4 SX0"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 81955 "PTA V4 SX1 X" extends "PTA V4 SX1"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
