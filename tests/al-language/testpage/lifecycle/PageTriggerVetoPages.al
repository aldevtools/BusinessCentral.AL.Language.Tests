// C=Card L=List S=ListPart; U=unnamed trigger, N=named, X=trigger only in the extension; 0/1=DelayedInsert off/on
page 86130"PTA V4 CU0"
{
    PageType = Card; SourceTable = "PTA V4 Row";
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86131"PTA V4 CU1"
{
    PageType = Card; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86132"PTA V4 LU0"
{
    PageType = List; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86133"PTA V4 LU1"
{
    PageType = List; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('I'); if S.PageAns('I', Rec.Id) = 1 then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('M'); if S.PageAns('M', Rec.Id) = 1 then exit(false); end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86134"PTA V4 CN0"
{
    PageType = Card; SourceTable = "PTA V4 Row";
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86135"PTA V4 CN1"
{
    PageType = Card; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86136"PTA V4 LN0"
{
    PageType = List; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86137"PTA V4 LN1"
{
    PageType = List; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86138"PTA V4 CX0"
{
    PageType = Card; SourceTable = "PTA V4 Row";
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86139"PTA V4 CX1"
{
    PageType = Card; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { group(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86140"PTA V4 LX0"
{
    PageType = List; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86141"PTA V4 LX1"
{
    PageType = List; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86142"PTA V4 SN0"
{
    PageType = ListPart; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    var S: Codeunit "PTA V4 State";
}
page 86143"PTA V4 SN1"
{
    PageType = ListPart; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    trigger OnInsertRecord(B: Boolean) Ok: Boolean begin S.Log('I'); case S.PageAns('I', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    trigger OnModifyRecord() Ok: Boolean begin S.Log('M'); case S.PageAns('M', Rec.Id) of 1: exit(false); 2: Ok := false; 3: S.SetNo(Ok); end; end;
    var S: Codeunit "PTA V4 State";
}
page 86144"PTA V4 SX0"
{
    PageType = ListPart; SourceTable = "PTA V4 Row";
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    var S: Codeunit "PTA V4 State";
}
page 86145"PTA V4 SX1"
{
    PageType = ListPart; SourceTable = "PTA V4 Row"; DelayedInsert = true;
    layout { area(content) { repeater(G) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } field(Other; Rec.Other) { } } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('A'); end; } action(Err) { trigger OnAction() begin Error('act'); end; } } }
    var S: Codeunit "PTA V4 State";
}
page 86146"PTA V4 PN0"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SN0") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86147"PTA V4 PN1"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SN1") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86148"PTA V4 PX0"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SX0") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
page 86149"PTA V4 PX1"
{
    PageType = Card; SourceTable = "PTA V4 Head";
    layout { area(content) { group(G) { field(Txt; Rec.Txt) { } } part(Lines; "PTA V4 SX1") { } } }
    actions { area(processing) { action(Act) { trigger OnAction() begin S.Log('HA'); end; } } }
    trigger OnClosePage() begin S.Log('Cl'); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 86130"PTA V4 CX0 X" extends "PTA V4 CX0"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 86131"PTA V4 CX1 X" extends "PTA V4 CX1"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 86132"PTA V4 LX0 X" extends "PTA V4 LX0"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 86133"PTA V4 LX1 X" extends "PTA V4 LX1"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 86134"PTA V4 SX0 X" extends "PTA V4 SX0"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
pageextension 86135"PTA V4 SX1 X" extends "PTA V4 SX1"
{
    trigger OnInsertRecord(B: Boolean): Boolean begin S.Log('XI'); if S.ExtNo('I', Rec.Id) then exit(false); end;
    trigger OnModifyRecord(): Boolean begin S.Log('XM'); if S.ExtNo('M', Rec.Id) then exit(false); end;
    var S: Codeunit "PTA V4 State";
}
