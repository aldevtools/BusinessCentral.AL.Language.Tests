// Area: the row an XmlPort table element reads next when its OnAfterGetRecord moved its own record variable or changed
//   its filters, key or direction (export). Measured rules:
//   1. After OnAfterGetRecord (also after currXMLport.Skip()) the element reads its next row from the position, filters
//      (every filter group), current key and direction the record variable has THEN. MaxOccurs = Unbounded exports that
//      row; MaxOccurs = Once reads it too and the record holds it; with no next row the record stays as the trigger left it.
//   2. The pass under a second parent row starts without the filters, current key and direction the trigger set.
//   3. An element with LinkTable and LinkFields: Reset or Clear in the trigger also drops the link filter for the rest of
//      that pass. SetRange on the link field adds to the link.
// Test names: rule or body shape _ element position. Cell names: element (Text: below a text element; TabNL: below a table
//   element, no LinkTable; TabLF: LinkTable and LinkFields) _ MinOccurs and MaxOccurs (Z, O = Zero, Once; O, U = Once,
//   Unbounded) _ n child rows Id 10, 20, ... (Flag is false in row 20; Val 2, 4, 1, 3; per parent row for TabLF, Id 110,
//   ... below parent 2) _ p parent rows _ body of OnAfterGetRecord (see procedure Move) _ group 1 set change in the same
//   body (see Change; No: none) _ order (CM: change then move; MC: move then change) _ R or S (Skip) _ the call of
//   OnAfterGetRecord that runs the body.
// The value: "row" + id per OnAfterGetRecord, "par" + parent id / held id in the parent trigger, "after" + the record
//   after the element as Id.ParentId.Flag.Val(filters|current key|ascending), "post" + the record in OnPostXmlPort, "#",
//   the document ([Id,Val] per element written, {p1:...} per parent row).
// BC versions: 28.5, 29.0 (standalone app, 42 of 42 tests pass)

table 63312 "REC FG1 R9 Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Val; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Val) { }
    }
}

table 63313 "REC FG1 R9 Par"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 63314 "REC FG1 R9 Blob"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63328 "REC FG1 R9 Set"
{
    SingleInstance = true;

    var
        A: Record "REC FG1 R9 Row";
        B: Record "REC FG1 R9 Row";
        Dirty: Boolean;
        Calls: Integer;
        Seen: Text;

    procedure Reset(Rows: Integer; Parents: Integer; Linked: Boolean)
    var
        R: Record "REC FG1 R9 Row";
        P: Record "REC FG1 R9 Par";
        I: Integer;
        V: List of [Integer];
    begin
        if Dirty then begin
            A.FilterGroup(1);
            A.SetRange(Id, 0, 1000);
            A.SetRange(Id);
            A.SetRange(Flag);
            A.FilterGroup(0);
            Dirty := false;
        end;
        R.DeleteAll();
        P.DeleteAll();
        V.Add(2);
        V.Add(4);
        V.Add(1);
        V.Add(3);
        for I := 1 to Rows do begin
            Row(I * 10, 1, I <> 2, V.Get(I));
            if (Parents = 2) and Linked then
                Row(100 + I * 10, 2, I <> 2, V.Get(I));
        end;
        P.Id := 1;
        P.Insert();
        if Parents = 2 then begin
            P.Id := 2;
            P.Insert();
        end;
        Calls := 0;
        Seen := '';
    end;

    local procedure Row(Id: Integer; ParentId: Integer; Flag: Boolean; Val: Integer)
    var
        R: Record "REC FG1 R9 Row";
    begin
        R.Id := Id;
        R.ParentId := ParentId;
        R.Flag := Flag;
        R.Val := Val;
        R.Insert();
    end;

    procedure Ins(Id: Integer)
    begin
        Row(Id, 1, true, 9);
    end;

    procedure Start(Which: Text)
    begin
        if Which = 'Back' then begin
            A.FilterGroup(1);
            A.SetRange(Flag, true);
            A.FilterGroup(0);
            Dirty := true;
        end;
    end;

    // a second variable makes the first set
    procedure OtherSets()
    begin
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        Dirty := true;
    end;

    // the variable that holds the set takes it back
    procedure HolderTakesBack()
    begin
        A.FilterGroup(1);
        A.SetRange(Flag);
        A.FilterGroup(0);
    end;

    procedure MarkDirty()
    begin
        Dirty := true;
    end;

    procedure CallNo(): Integer
    begin
        Calls += 1;
        if Calls > 30 then
            Error('LOOP %1', CopyStr(Seen, 1, 300));
        exit(Calls);
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Document(var Blob: Record "REC FG1 R9 Blob" temporary): Text
    var
        InS: InStream;
        Line: Text;
        Doc: Text;
        Tab: Text[1];
    begin
        Tab[1] := 9;
        Blob.Data.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Line := DelChr(Line, '<>', ' ' + Tab);
            if (Line <> '') and (StrPos(Line, '<?xml') = 0) then
                Doc += Line;
        end;
        Doc := Doc.Replace('<R>', '').Replace('</R>', '').Replace('<R />', '').Replace('<A />', '').Replace('<A></A>', '');
        Doc := Doc.Replace('<P>', '{').Replace('</P>', '}').Replace('<K>', 'p').Replace('</K>', ':');
        Doc := Doc.Replace('<C>', '[').Replace('</C>', ']').Replace('<C />', '[]');
        exit(Doc.Replace('<I>', '').Replace('</I>', '').Replace('<V>', ',').Replace('</V>', ''));
    end;
}

xmlport 63342 "REC FG1 R9 Text OO M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

xmlport 63343 "REC FG1 R9 Text ZU M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

xmlport 63344 "REC FG1 R9 Text ZO M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

xmlport 63345 "REC FG1 R9 TabNL OO M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R9 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

xmlport 63346 "REC FG1 R9 TabNL ZU M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R9 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

xmlport 63347 "REC FG1 R9 TabNL ZO M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R9 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

xmlport 63348 "REC FG1 R9 TabLF OO M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R9 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

xmlport 63349 "REC FG1 R9 TabLF ZU M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R9 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R9 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        if Order = 'CM' then
                            Change();
                        Move();
                        if Order = 'MC' then
                            Change();
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R9 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        Order: Text;
        DoSkip: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewOrder: Text; Skip: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        Order := NewOrder;
        DoSkip := Skip;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R9 Set";
    begin
        case Body of
            'GetBef':
                begin
                    S.Ins(5);
                    C.Get(5);
                end;
            'GetAft':
                if C.Get(20) then;
            'GetFar':
                if C.Get(30) then;
            'GetFirst':
                C.Get(10);
            'Next':
                if C.Next() = 0 then;
            'Prev':
                if C.Next(-1) = 0 then;
            'PrevIns':
                begin
                    S.Ins(5);
                    if C.Next(-1) = 0 then;
                end;
            'FindLast':
                if C.FindLast() then;
            'KeyAft':
                C.Id := 25;
            'KeyBef':
                C.Id := 5;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'ParAsg':
                C.ParentId := 9;
            'RangeHi':
                C.SetRange(Id, 25, 99);
            'RangeCur':
                C.SetRange(Id, C.Id);
            'RangeOth':
                C.SetRange(Flag, true);
            'RangeG2':
                begin
                    C.FilterGroup(2);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                end;
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'DescIns':
                begin
                    S.Ins(5);
                    C.Ascending(false);
                end;
            'Reset':
                C.Reset();
            'Init':
                C.Init();
            'Clear':
                Clear(C);
            'Ren25':
                C.Rename(25);
            'Ren35':
                C.Rename(35);
            'Delete':
                C.Delete();
            'InsAft':
                S.Ins(15);
            'InsBef':
                S.Ins(5);
            'RangeLink':
                C.SetRange(ParentId, 2);
        end;
    end;
}

codeunit 63329 "REC FG1 R9 Moved Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FewRows_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n1_p1_Clear_No_N_R_1', RunTextOO(1, 1, 'Clear', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[0,0]');
        Check(Observer, 'Text_OO_n1_p1_Delete_No_N_R_1', RunTextOO(1, 1, 'Delete', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OO_n1_p1_GetBef_No_N_R_1', RunTextOO(1, 1, 'GetBef', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_OO_n2_p1_GetFar_No_N_R_1', RunTextOO(2, 1, 'GetFar', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OO_n1_p1_KeyBef_No_N_R_1', RunTextOO(1, 1, 'KeyBef', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,2]');
        Check(Observer, 'Text_OO_n1_p1_Next_No_N_R_1', RunTextOO(1, 1, 'Next', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OO_n2_p1_Next_No_N_R_1', RunTextOO(2, 1, 'Next', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[20,4]');
        Check(Observer, 'Text_OO_n2_p1_RangeHi_No_N_R_1', RunTextOO(2, 1, 'RangeHi', 'No', 'N', false, 1), 'row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n1_p1_Clear_No_N_R_1', RunTextZU(1, 1, 'Clear', 'No', 'N', false, 1), 'row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[0,0][10,2]');
        Check(Observer, 'Text_ZU_n1_p1_Delete_No_N_R_1', RunTextZU(1, 1, 'Delete', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n1_p1_GetBef_No_N_R_1', RunTextZU(1, 1, 'GetBef', 'No', 'N', false, 1), 'row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9][10,2]');
        Check(Observer, 'Text_ZU_n2_p1_GetFar_No_N_R_1', RunTextZU(2, 1, 'GetFar', 'No', 'N', false, 1), 'row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2][20,4]');
        Check(Observer, 'Text_ZU_n1_p1_KeyBef_No_N_R_1', RunTextZU(1, 1, 'KeyBef', 'No', 'N', false, 1), 'row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,2][10,2]');
        Check(Observer, 'Text_ZU_n1_p1_Next_No_N_R_1', RunTextZU(1, 1, 'Next', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n2_p1_Next_No_N_R_1', RunTextZU(2, 1, 'Next', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[20,4]');
        Check(Observer, 'Text_ZU_n2_p1_RangeHi_No_N_R_1', RunTextZU(2, 1, 'RangeHi', 'No', 'N', false, 1), 'row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #[10,2]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_ResetClear_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_Clear_No_N_R_1', RunTextOO(3, 1, 'Clear', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[0,0]');
        Check(Observer, 'Text_OO_n3_p1_Reset_No_N_R_1', RunTextOO(3, 1, 'Reset', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_Clear_No_N_R_1', RunTextZU(3, 1, 'Clear', 'No', 'N', false, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[0,0][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Reset_No_N_R_1', RunTextZU(3, 1, 'Reset', 'No', 'N', false, 1), 'row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Write_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_Delete_No_N_R_1', RunTextOO(3, 1, 'Delete', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_InsAft_No_N_R_1', RunTextOO(3, 1, 'InsAft', 'No', 'N', false, 1), 'row10 after15.1.1.9(|Id|Yes) post15.1.1.9 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_InsBef_No_N_R_1', RunTextOO(3, 1, 'InsBef', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_Ren25_No_N_R_1', RunTextOO(3, 1, 'Ren25', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[25,2]');
        Check(Observer, 'Text_OO_n3_p1_Ren35_No_N_R_1', RunTextOO(3, 1, 'Ren35', 'No', 'N', false, 1), 'row10 after35.1.1.2(|Id|Yes) post35.1.1.2 #[35,2]');
        Check(Observer, 'Text_ZU_n3_p1_Delete_No_N_R_1', RunTextZU(3, 1, 'Delete', 'No', 'N', false, 1), 'row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_InsAft_No_N_R_1', RunTextZU(3, 1, 'InsAft', 'No', 'N', false, 1), 'row10 row15 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][15,9][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_InsBef_No_N_R_1', RunTextZU(3, 1, 'InsBef', 'No', 'N', false, 1), 'row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Ren25_No_N_R_1', RunTextZU(3, 1, 'Ren25', 'No', 'N', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[25,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Ren35_No_N_R_1', RunTextZU(3, 1, 'Ren35', 'No', 'N', false, 1), 'row10 after35.1.1.2(|Id|Yes) post35.1.1.2 #[35,2]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_KeyDirection_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_Desc_No_N_R_1', RunTextOO(3, 1, 'Desc', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|No) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_DescIns_No_N_R_1', RunTextOO(3, 1, 'DescIns', 'No', 'N', false, 1), 'row10 after5.1.1.9(|Id|No) post5.1.1.9 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_SetKey_No_N_R_1', RunTextOO(3, 1, 'SetKey', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_Desc_No_N_R_1', RunTextZU(3, 1, 'Desc', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|No) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_DescIns_No_N_R_1', RunTextZU(3, 1, 'DescIns', 'No', 'N', false, 1), 'row10 row5 after5.1.1.9(|Id|No) post5.1.1.9 #[10,2][5,9]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_No_N_R_1', RunTextZU(3, 1, 'SetKey', 'No', 'N', false, 1), 'row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2][20,4]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_NextFind_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_FindLast_No_N_R_1', RunTextOO(3, 1, 'FindLast', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_OO_n3_p1_Next_No_N_R_1', RunTextOO(3, 1, 'Next', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_OO_n3_p1_PrevIns_No_N_R_1', RunTextOO(3, 1, 'PrevIns', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_ZU_n3_p1_FindLast_No_N_R_1', RunTextZU(3, 1, 'FindLast', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Next_No_N_R_1', RunTextZU(3, 1, 'Next', 'No', 'N', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_PrevIns_No_N_R_1', RunTextZU(3, 1, 'PrevIns', 'No', 'N', false, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][20,4][30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Assign_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_FldAsg_No_N_R_1', RunTextOO(3, 1, 'FldAsg', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,7]');
        Check(Observer, 'Text_OO_n3_p1_Init_No_N_R_1', RunTextOO(3, 1, 'Init', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,0]');
        Check(Observer, 'Text_OO_n3_p1_KeyAft_No_N_R_1', RunTextOO(3, 1, 'KeyAft', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[25,2]');
        Check(Observer, 'Text_OO_n3_p1_KeyBef_No_N_R_1', RunTextOO(3, 1, 'KeyBef', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,2]');
        Check(Observer, 'Text_OO_n3_p1_None_No_N_R_1', RunTextOO(3, 1, 'None', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_ParAsg_No_N_R_1', RunTextOO(3, 1, 'ParAsg', 'No', 'N', false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_FldAsg_No_N_R_1', RunTextZU(3, 1, 'FldAsg', 'No', 'N', false, 1), 'row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,7][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Init_No_N_R_1', RunTextZU(3, 1, 'Init', 'No', 'N', false, 1), 'row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,0][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_KeyAft_No_N_R_1', RunTextZU(3, 1, 'KeyAft', 'No', 'N', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[25,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_KeyBef_No_N_R_1', RunTextZU(3, 1, 'KeyBef', 'No', 'N', false, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,2][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_None_No_N_R_1', RunTextZU(3, 1, 'None', 'No', 'N', false, 1), 'row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_ParAsg_No_N_R_1', RunTextZU(3, 1, 'ParAsg', 'No', 'N', false, 1), 'row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Get_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_GetAft_No_N_R_1', RunTextOO(3, 1, 'GetAft', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_OO_n3_p1_GetBef_No_N_R_1', RunTextOO(3, 1, 'GetBef', 'No', 'N', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_OO_n3_p1_GetFar_No_N_R_1', RunTextOO(3, 1, 'GetFar', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_No_N_R_1', RunTextZU(3, 1, 'GetAft', 'No', 'N', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_No_N_R_1', RunTextZU(3, 1, 'GetBef', 'No', 'N', false, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_No_N_R_1', RunTextZU(3, 1, 'GetFar', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Skip_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_GetAft_No_N_S_1', RunTextOO(3, 1, 'GetAft', 'No', 'N', true, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #');
        Check(Observer, 'Text_OO_n3_p1_GetBef_No_N_S_1', RunTextOO(3, 1, 'GetBef', 'No', 'N', true, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #');
        Check(Observer, 'Text_OO_n3_p1_GetFar_No_N_S_1', RunTextOO(3, 1, 'GetFar', 'No', 'N', true, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #');
        Check(Observer, 'Text_OO_n3_p1_Next_No_N_S_1', RunTextOO(3, 1, 'Next', 'No', 'N', true, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #');
        Check(Observer, 'Text_OO_n3_p1_PrevIns_No_N_S_1', RunTextOO(3, 1, 'PrevIns', 'No', 'N', true, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #');
        Check(Observer, 'Text_OO_n3_p1_RangeCur_No_N_S_1', RunTextOO(3, 1, 'RangeCur', 'No', 'N', true, 1), 'row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #');
        Check(Observer, 'Text_OO_n3_p1_RangeG2_No_N_S_1', RunTextOO(3, 1, 'RangeG2', 'No', 'N', true, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #');
        Check(Observer, 'Text_OO_n3_p1_RangeHi_No_N_S_1', RunTextOO(3, 1, 'RangeHi', 'No', 'N', true, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #');
        Check(Observer, 'Text_OO_n3_p1_RangeOth_No_N_S_1', RunTextOO(3, 1, 'RangeOth', 'No', 'N', true, 1), 'row10 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_No_N_S_1', RunTextZU(3, 1, 'GetAft', 'No', 'N', true, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_No_N_S_1', RunTextZU(3, 1, 'GetBef', 'No', 'N', true, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_No_N_S_1', RunTextZU(3, 1, 'GetFar', 'No', 'N', true, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #');
        Check(Observer, 'Text_ZU_n3_p1_Next_No_N_S_1', RunTextZU(3, 1, 'Next', 'No', 'N', true, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_PrevIns_No_N_S_1', RunTextZU(3, 1, 'PrevIns', 'No', 'N', true, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeCur_No_N_S_1', RunTextZU(3, 1, 'RangeCur', 'No', 'N', true, 1), 'row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #');
        Check(Observer, 'Text_ZU_n3_p1_RangeG2_No_N_S_1', RunTextZU(3, 1, 'RangeG2', 'No', 'N', true, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_No_N_S_1', RunTextZU(3, 1, 'RangeHi', 'No', 'N', true, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeOth_No_N_S_1', RunTextZU(3, 1, 'RangeOth', 'No', 'N', true, 1), 'row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #[30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Filter_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_n3_p1_RangeCur_No_N_R_1', RunTextOO(3, 1, 'RangeCur', 'No', 'N', false, 1), 'row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_RangeG2_No_N_R_1', RunTextOO(3, 1, 'RangeG2', 'No', 'N', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_RangeHi_No_N_R_1', RunTextOO(3, 1, 'RangeHi', 'No', 'N', false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_OO_n3_p1_RangeOth_No_N_R_1', RunTextOO(3, 1, 'RangeOth', 'No', 'N', false, 1), 'row10 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_RangeCur_No_N_R_1', RunTextZU(3, 1, 'RangeCur', 'No', 'N', false, 1), 'row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_RangeG2_No_N_R_1', RunTextZU(3, 1, 'RangeG2', 'No', 'N', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_No_N_R_1', RunTextZU(3, 1, 'RangeHi', 'No', 'N', false, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeOth_No_N_R_1', RunTextZU(3, 1, 'RangeOth', 'No', 'N', false, 1), 'row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure SetChange_First_CM()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_ZO_n3_p1_GetAft_First_CM_R_1', RunTextZO(3, 1, 'GetAft', 'First', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_GetBef_First_CM_R_1', RunTextZO(3, 1, 'GetBef', 'First', 'CM', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_ZO_n3_p1_GetFar_First_CM_R_1', RunTextZO(3, 1, 'GetFar', 'First', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_Next_First_CM_R_1', RunTextZO(3, 1, 'Next', 'First', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_RangeHi_First_CM_R_1', RunTextZO(3, 1, 'RangeHi', 'First', 'CM', false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_ZO_n3_p1_SetKey_First_CM_R_1', RunTextZO(3, 1, 'SetKey', 'First', 'CM', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_First_CM_R_1', RunTextZU(3, 1, 'GetAft', 'First', 'CM', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_First_CM_R_1', RunTextZU(3, 1, 'GetBef', 'First', 'CM', false, 1), 'row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_First_CM_R_1', RunTextZU(3, 1, 'GetFar', 'First', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Next_First_CM_R_1', RunTextZU(3, 1, 'Next', 'First', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_First_CM_R_1', RunTextZU(3, 1, 'RangeHi', 'First', 'CM', false, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_First_CM_R_1', RunTextZU(3, 1, 'SetKey', 'First', 'CM', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'TabNL_ZO_n3_p1_GetAft_First_CM_R_1', RunTabNLZO(3, 1, 'GetAft', 'First', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetBef_First_CM_R_1', RunTabNLZO(3, 1, 'GetBef', 'First', 'CM', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetFar_First_CM_R_1', RunTabNLZO(3, 1, 'GetFar', 'First', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_Next_First_CM_R_1', RunTabNLZO(3, 1, 'Next', 'First', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_RangeHi_First_CM_R_1', RunTabNLZO(3, 1, 'RangeHi', 'First', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZO_n3_p1_SetKey_First_CM_R_1', RunTabNLZO(3, 1, 'SetKey', 'First', 'CM', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_First_CM_R_1', RunTabLFZU(3, 1, 'GetAft', 'First', 'CM', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_First_CM_R_1', RunTabLFZU(3, 1, 'GetBef', 'First', 'CM', false, 1), 'par1/0 row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_First_CM_R_1', RunTabLFZU(3, 1, 'GetFar', 'First', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_First_CM_R_1', RunTabLFZU(3, 1, 'Next', 'First', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_First_CM_R_1', RunTabLFZU(3, 1, 'RangeHi', 'First', 'CM', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_First_CM_R_1', RunTabLFZU(3, 1, 'SetKey', 'First', 'CM', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure SetChange_First_MC()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_ZO_n3_p1_GetAft_First_MC_R_1', RunTextZO(3, 1, 'GetAft', 'First', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_GetBef_First_MC_R_1', RunTextZO(3, 1, 'GetBef', 'First', 'MC', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_ZO_n3_p1_GetFar_First_MC_R_1', RunTextZO(3, 1, 'GetFar', 'First', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_Next_First_MC_R_1', RunTextZO(3, 1, 'Next', 'First', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_RangeHi_First_MC_R_1', RunTextZO(3, 1, 'RangeHi', 'First', 'MC', false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_ZO_n3_p1_SetKey_First_MC_R_1', RunTextZO(3, 1, 'SetKey', 'First', 'MC', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_First_MC_R_1', RunTextZU(3, 1, 'GetAft', 'First', 'MC', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_First_MC_R_1', RunTextZU(3, 1, 'GetBef', 'First', 'MC', false, 1), 'row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_First_MC_R_1', RunTextZU(3, 1, 'GetFar', 'First', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Next_First_MC_R_1', RunTextZU(3, 1, 'Next', 'First', 'MC', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_First_MC_R_1', RunTextZU(3, 1, 'RangeHi', 'First', 'MC', false, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_First_MC_R_1', RunTextZU(3, 1, 'SetKey', 'First', 'MC', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'TabNL_ZO_n3_p1_GetAft_First_MC_R_1', RunTabNLZO(3, 1, 'GetAft', 'First', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetBef_First_MC_R_1', RunTabNLZO(3, 1, 'GetBef', 'First', 'MC', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetFar_First_MC_R_1', RunTabNLZO(3, 1, 'GetFar', 'First', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_Next_First_MC_R_1', RunTabNLZO(3, 1, 'Next', 'First', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_RangeHi_First_MC_R_1', RunTabNLZO(3, 1, 'RangeHi', 'First', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZO_n3_p1_SetKey_First_MC_R_1', RunTabNLZO(3, 1, 'SetKey', 'First', 'MC', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_First_MC_R_1', RunTabLFZU(3, 1, 'GetAft', 'First', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_First_MC_R_1', RunTabLFZU(3, 1, 'GetBef', 'First', 'MC', false, 1), 'par1/0 row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_First_MC_R_1', RunTabLFZU(3, 1, 'GetFar', 'First', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_First_MC_R_1', RunTabLFZU(3, 1, 'Next', 'First', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_First_MC_R_1', RunTabLFZU(3, 1, 'RangeHi', 'First', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_First_MC_R_1', RunTabLFZU(3, 1, 'SetKey', 'First', 'MC', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure SetChange_Back_CM()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_ZO_n3_p1_GetAft_Back_CM_R_1', RunTextZO(3, 1, 'GetAft', 'Back', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_GetBef_Back_CM_R_1', RunTextZO(3, 1, 'GetBef', 'Back', 'CM', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_ZO_n3_p1_GetFar_Back_CM_R_1', RunTextZO(3, 1, 'GetFar', 'Back', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_Next_Back_CM_R_1', RunTextZO(3, 1, 'Next', 'Back', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_RangeHi_Back_CM_R_1', RunTextZO(3, 1, 'RangeHi', 'Back', 'CM', false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_ZO_n3_p1_SetKey_Back_CM_R_1', RunTextZO(3, 1, 'SetKey', 'Back', 'CM', false, 1), 'row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_Back_CM_R_1', RunTextZU(3, 1, 'GetAft', 'Back', 'CM', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_Back_CM_R_1', RunTextZU(3, 1, 'GetBef', 'Back', 'CM', false, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_Back_CM_R_1', RunTextZU(3, 1, 'GetFar', 'Back', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Next_Back_CM_R_1', RunTextZU(3, 1, 'Next', 'Back', 'CM', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_Back_CM_R_1', RunTextZU(3, 1, 'RangeHi', 'Back', 'CM', false, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_Back_CM_R_1', RunTextZU(3, 1, 'SetKey', 'Back', 'CM', false, 1), 'row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2][20,4]');
        Check(Observer, 'TabNL_ZO_n3_p1_GetAft_Back_CM_R_1', RunTabNLZO(3, 1, 'GetAft', 'Back', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetBef_Back_CM_R_1', RunTabNLZO(3, 1, 'GetBef', 'Back', 'CM', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetFar_Back_CM_R_1', RunTabNLZO(3, 1, 'GetFar', 'Back', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_Next_Back_CM_R_1', RunTabNLZO(3, 1, 'Next', 'Back', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_RangeHi_Back_CM_R_1', RunTabNLZO(3, 1, 'RangeHi', 'Back', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZO_n3_p1_SetKey_Back_CM_R_1', RunTabNLZO(3, 1, 'SetKey', 'Back', 'CM', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_Back_CM_R_1', RunTabLFZU(3, 1, 'GetAft', 'Back', 'CM', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_Back_CM_R_1', RunTabLFZU(3, 1, 'GetBef', 'Back', 'CM', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_Back_CM_R_1', RunTabLFZU(3, 1, 'GetFar', 'Back', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_Back_CM_R_1', RunTabLFZU(3, 1, 'Next', 'Back', 'CM', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_Back_CM_R_1', RunTabLFZU(3, 1, 'RangeHi', 'Back', 'CM', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_Back_CM_R_1', RunTabLFZU(3, 1, 'SetKey', 'Back', 'CM', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure SetChange_Back_MC()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_ZO_n3_p1_GetAft_Back_MC_R_1', RunTextZO(3, 1, 'GetAft', 'Back', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_GetBef_Back_MC_R_1', RunTextZO(3, 1, 'GetBef', 'Back', 'MC', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_ZO_n3_p1_GetFar_Back_MC_R_1', RunTextZO(3, 1, 'GetFar', 'Back', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_Next_Back_MC_R_1', RunTextZO(3, 1, 'Next', 'Back', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_RangeHi_Back_MC_R_1', RunTextZO(3, 1, 'RangeHi', 'Back', 'MC', false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_ZO_n3_p1_SetKey_Back_MC_R_1', RunTextZO(3, 1, 'SetKey', 'Back', 'MC', false, 1), 'row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_Back_MC_R_1', RunTextZU(3, 1, 'GetAft', 'Back', 'MC', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_Back_MC_R_1', RunTextZU(3, 1, 'GetBef', 'Back', 'MC', false, 1), 'row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_Back_MC_R_1', RunTextZU(3, 1, 'GetFar', 'Back', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Next_Back_MC_R_1', RunTextZU(3, 1, 'Next', 'Back', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_Back_MC_R_1', RunTextZU(3, 1, 'RangeHi', 'Back', 'MC', false, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_Back_MC_R_1', RunTextZU(3, 1, 'SetKey', 'Back', 'MC', false, 1), 'row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2][20,4]');
        Check(Observer, 'TabNL_ZO_n3_p1_GetAft_Back_MC_R_1', RunTabNLZO(3, 1, 'GetAft', 'Back', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetBef_Back_MC_R_1', RunTabNLZO(3, 1, 'GetBef', 'Back', 'MC', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetFar_Back_MC_R_1', RunTabNLZO(3, 1, 'GetFar', 'Back', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_Next_Back_MC_R_1', RunTabNLZO(3, 1, 'Next', 'Back', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_RangeHi_Back_MC_R_1', RunTabNLZO(3, 1, 'RangeHi', 'Back', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZO_n3_p1_SetKey_Back_MC_R_1', RunTabNLZO(3, 1, 'SetKey', 'Back', 'MC', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_Back_MC_R_1', RunTabLFZU(3, 1, 'GetAft', 'Back', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_Back_MC_R_1', RunTabLFZU(3, 1, 'GetBef', 'Back', 'MC', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_Back_MC_R_1', RunTabLFZU(3, 1, 'GetFar', 'Back', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_Back_MC_R_1', RunTabLFZU(3, 1, 'Next', 'Back', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_Back_MC_R_1', RunTabLFZU(3, 1, 'RangeHi', 'Back', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_Back_MC_R_1', RunTabLFZU(3, 1, 'SetKey', 'Back', 'MC', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure SetChange_Own_CM()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_ZO_n3_p1_GetAft_Own_CM_R_1', RunTextZO(3, 1, 'GetAft', 'Own', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_GetBef_Own_CM_R_1', RunTextZO(3, 1, 'GetBef', 'Own', 'CM', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_ZO_n3_p1_GetFar_Own_CM_R_1', RunTextZO(3, 1, 'GetFar', 'Own', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_Next_Own_CM_R_1', RunTextZO(3, 1, 'Next', 'Own', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_RangeHi_Own_CM_R_1', RunTextZO(3, 1, 'RangeHi', 'Own', 'CM', false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_ZO_n3_p1_SetKey_Own_CM_R_1', RunTextZO(3, 1, 'SetKey', 'Own', 'CM', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_Own_CM_R_1', RunTextZU(3, 1, 'GetAft', 'Own', 'CM', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_Own_CM_R_1', RunTextZU(3, 1, 'GetBef', 'Own', 'CM', false, 1), 'row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_Own_CM_R_1', RunTextZU(3, 1, 'GetFar', 'Own', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Next_Own_CM_R_1', RunTextZU(3, 1, 'Next', 'Own', 'CM', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_Own_CM_R_1', RunTextZU(3, 1, 'RangeHi', 'Own', 'CM', false, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_Own_CM_R_1', RunTextZU(3, 1, 'SetKey', 'Own', 'CM', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'TabNL_ZO_n3_p1_GetAft_Own_CM_R_1', RunTabNLZO(3, 1, 'GetAft', 'Own', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetBef_Own_CM_R_1', RunTabNLZO(3, 1, 'GetBef', 'Own', 'CM', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetFar_Own_CM_R_1', RunTabNLZO(3, 1, 'GetFar', 'Own', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_Next_Own_CM_R_1', RunTabNLZO(3, 1, 'Next', 'Own', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_RangeHi_Own_CM_R_1', RunTabNLZO(3, 1, 'RangeHi', 'Own', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZO_n3_p1_SetKey_Own_CM_R_1', RunTabNLZO(3, 1, 'SetKey', 'Own', 'CM', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_Own_CM_R_1', RunTabLFZU(3, 1, 'GetAft', 'Own', 'CM', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_Own_CM_R_1', RunTabLFZU(3, 1, 'GetBef', 'Own', 'CM', false, 1), 'par1/0 row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_Own_CM_R_1', RunTabLFZU(3, 1, 'GetFar', 'Own', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_Own_CM_R_1', RunTabLFZU(3, 1, 'Next', 'Own', 'CM', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_Own_CM_R_1', RunTabLFZU(3, 1, 'RangeHi', 'Own', 'CM', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_Own_CM_R_1', RunTabLFZU(3, 1, 'SetKey', 'Own', 'CM', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure SetChange_Own_MC()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_ZO_n3_p1_GetAft_Own_MC_R_1', RunTextZO(3, 1, 'GetAft', 'Own', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_GetBef_Own_MC_R_1', RunTextZO(3, 1, 'GetBef', 'Own', 'MC', false, 1), 'row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #[5,9]');
        Check(Observer, 'Text_ZO_n3_p1_GetFar_Own_MC_R_1', RunTextZO(3, 1, 'GetFar', 'Own', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZO_n3_p1_Next_Own_MC_R_1', RunTextZO(3, 1, 'Next', 'Own', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_ZO_n3_p1_RangeHi_Own_MC_R_1', RunTextZO(3, 1, 'RangeHi', 'Own', 'MC', false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_ZO_n3_p1_SetKey_Own_MC_R_1', RunTextZO(3, 1, 'SetKey', 'Own', 'MC', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_ZU_n3_p1_GetAft_Own_MC_R_1', RunTextZU(3, 1, 'GetAft', 'Own', 'MC', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetBef_Own_MC_R_1', RunTextZU(3, 1, 'GetBef', 'Own', 'MC', false, 1), 'row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[5,9][10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_GetFar_Own_MC_R_1', RunTextZU(3, 1, 'GetFar', 'Own', 'MC', false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Next_Own_MC_R_1', RunTextZU(3, 1, 'Next', 'Own', 'MC', false, 1), 'row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeHi_Own_MC_R_1', RunTextZU(3, 1, 'RangeHi', 'Own', 'MC', false, 1), 'row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_Own_MC_R_1', RunTextZU(3, 1, 'SetKey', 'Own', 'MC', false, 1), 'row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'TabNL_ZO_n3_p1_GetAft_Own_MC_R_1', RunTabNLZO(3, 1, 'GetAft', 'Own', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetBef_Own_MC_R_1', RunTabNLZO(3, 1, 'GetBef', 'Own', 'MC', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_ZO_n3_p1_GetFar_Own_MC_R_1', RunTabNLZO(3, 1, 'GetFar', 'Own', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZO_n3_p1_Next_Own_MC_R_1', RunTabNLZO(3, 1, 'Next', 'Own', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZO_n3_p1_RangeHi_Own_MC_R_1', RunTabNLZO(3, 1, 'RangeHi', 'Own', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZO_n3_p1_SetKey_Own_MC_R_1', RunTabNLZO(3, 1, 'SetKey', 'Own', 'MC', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_Own_MC_R_1', RunTabLFZU(3, 1, 'GetAft', 'Own', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_Own_MC_R_1', RunTabLFZU(3, 1, 'GetBef', 'Own', 'MC', false, 1), 'par1/0 row10 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_Own_MC_R_1', RunTabLFZU(3, 1, 'GetFar', 'Own', 'MC', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_Own_MC_R_1', RunTabLFZU(3, 1, 'Next', 'Own', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_Own_MC_R_1', RunTabLFZU(3, 1, 'RangeHi', 'Own', 'MC', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_Own_MC_R_1', RunTabLFZU(3, 1, 'SetKey', 'Own', 'MC', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_SecondRow_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_ZU_n3_p1_Clear_No_N_R_2', RunTextZU(3, 1, 'Clear', 'No', 'N', false, 2), 'row10 row20 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][0,0][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Desc_No_N_R_2', RunTextZU(3, 1, 'Desc', 'No', 'N', false, 2), 'row10 row20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #[10,2][20,4][10,2]');
        Check(Observer, 'Text_ZU_n3_p1_GetFirst_No_N_R_2', RunTextZU(3, 1, 'GetFirst', 'No', 'N', false, 2), 'row10 row20 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_Prev_No_N_R_2', RunTextZU(3, 1, 'Prev', 'No', 'N', false, 2), 'row10 row20 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2][10,2][20,4][30,1]');
        Check(Observer, 'Text_ZU_n3_p1_RangeCur_No_N_R_2', RunTextZU(3, 1, 'RangeCur', 'No', 'N', false, 2), 'row10 row20 after20.1.0.4(Id: 20|Id|Yes) post20.1.0.4 #[10,2][20,4]');
        Check(Observer, 'Text_ZU_n3_p1_SetKey_No_N_R_2', RunTextZU(3, 1, 'SetKey', 'No', 'N', false, 2), 'row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2][20,4]');
        Observer.Verify();
    end;

    [Test]
    procedure FewRows_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n1_p1_Clear_No_N_R_1', RunTabNLOO(1, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0]}');
        Check(Observer, 'TabNL_OO_n1_p1_Delete_No_N_R_1', RunTabNLOO(1, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p1_GetBef_No_N_R_1', RunTabNLOO(1, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_OO_n2_p1_GetFar_No_N_R_1', RunTabNLOO(2, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p1_KeyBef_No_N_R_1', RunTabNLOO(1, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,2]}');
        Check(Observer, 'TabNL_OO_n1_p1_Next_No_N_R_1', RunTabNLOO(1, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p1_Next_No_N_R_1', RunTabNLOO(2, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}');
        Check(Observer, 'TabNL_OO_n2_p1_RangeHi_No_N_R_1', RunTabNLOO(2, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p1_Clear_No_N_R_1', RunTabNLZU(1, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0][10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p1_Delete_No_N_R_1', RunTabNLZU(1, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p1_GetBef_No_N_R_1', RunTabNLZU(1, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9][10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p1_GetFar_No_N_R_1', RunTabNLZU(2, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n1_p1_KeyBef_No_N_R_1', RunTabNLZU(1, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,2][10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p1_Next_No_N_R_1', RunTabNLZU(1, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p1_Next_No_N_R_1', RunTabNLZU(2, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p1_RangeHi_No_N_R_1', RunTabNLZU(2, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_ResetClear_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_Clear_No_N_R_1', RunTabNLOO(3, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0]}');
        Check(Observer, 'TabNL_OO_n3_p1_Reset_No_N_R_1', RunTabNLOO(3, 1, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Clear_No_N_R_1', RunTabNLZU(3, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[0,0][10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Reset_No_N_R_1', RunTabNLZU(3, 1, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Write_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_Delete_No_N_R_1', RunTabNLOO(3, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_InsAft_No_N_R_1', RunTabNLOO(3, 1, 'InsAft', 'No', 'N', false, 1), 'par1/0 row10 after15.1.1.9(|Id|Yes) post15.1.1.9 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_InsBef_No_N_R_1', RunTabNLOO(3, 1, 'InsBef', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_Ren25_No_N_R_1', RunTabNLOO(3, 1, 'Ren25', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_Ren35_No_N_R_1', RunTabNLOO(3, 1, 'Ren35', 'No', 'N', false, 1), 'par1/0 row10 after35.1.1.2(|Id|Yes) post35.1.1.2 #{p1:[35,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Delete_No_N_R_1', RunTabNLZU(3, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_InsAft_No_N_R_1', RunTabNLZU(3, 1, 'InsAft', 'No', 'N', false, 1), 'par1/0 row10 row15 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][15,9][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_InsBef_No_N_R_1', RunTabNLZU(3, 1, 'InsBef', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Ren25_No_N_R_1', RunTabNLZU(3, 1, 'Ren25', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Ren35_No_N_R_1', RunTabNLZU(3, 1, 'Ren35', 'No', 'N', false, 1), 'par1/0 row10 after35.1.1.2(|Id|Yes) post35.1.1.2 #{p1:[35,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_KeyDirection_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_Desc_No_N_R_1', RunTabNLOO(3, 1, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_DescIns_No_N_R_1', RunTabNLOO(3, 1, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 after5.1.1.9(|Id|No) post5.1.1.9 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_SetKey_No_N_R_1', RunTabNLOO(3, 1, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Desc_No_N_R_1', RunTabNLZU(3, 1, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_DescIns_No_N_R_1', RunTabNLZU(3, 1, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 row5 after5.1.1.9(|Id|No) post5.1.1.9 #{p1:[10,2][5,9]}');
        Check(Observer, 'TabNL_ZU_n3_p1_SetKey_No_N_R_1', RunTabNLZU(3, 1, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_NextFind_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_FindLast_No_N_R_1', RunTabNLOO(3, 1, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_OO_n3_p1_Next_No_N_R_1', RunTabNLOO(3, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_OO_n3_p1_PrevIns_No_N_R_1', RunTabNLOO(3, 1, 'PrevIns', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_ZU_n3_p1_FindLast_No_N_R_1', RunTabNLZU(3, 1, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Next_No_N_R_1', RunTabNLZU(3, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_PrevIns_No_N_R_1', RunTabNLZU(3, 1, 'PrevIns', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Assign_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_FldAsg_No_N_R_1', RunTabNLOO(3, 1, 'FldAsg', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,7]}');
        Check(Observer, 'TabNL_OO_n3_p1_Init_No_N_R_1', RunTabNLOO(3, 1, 'Init', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,0]}');
        Check(Observer, 'TabNL_OO_n3_p1_KeyAft_No_N_R_1', RunTabNLOO(3, 1, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_KeyBef_No_N_R_1', RunTabNLOO(3, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_None_No_N_R_1', RunTabNLOO(3, 1, 'None', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_ParAsg_No_N_R_1', RunTabNLOO(3, 1, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_FldAsg_No_N_R_1', RunTabNLZU(3, 1, 'FldAsg', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,7][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Init_No_N_R_1', RunTabNLZU(3, 1, 'Init', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,0][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_KeyAft_No_N_R_1', RunTabNLZU(3, 1, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_KeyBef_No_N_R_1', RunTabNLZU(3, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,2][10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_None_No_N_R_1', RunTabNLZU(3, 1, 'None', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_ParAsg_No_N_R_1', RunTabNLZU(3, 1, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Get_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_GetAft_No_N_R_1', RunTabNLOO(3, 1, 'GetAft', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_OO_n3_p1_GetBef_No_N_R_1', RunTabNLOO(3, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabNL_OO_n3_p1_GetFar_No_N_R_1', RunTabNLOO(3, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_GetAft_No_N_R_1', RunTabNLZU(3, 1, 'GetAft', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_GetBef_No_N_R_1', RunTabNLZU(3, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_GetFar_No_N_R_1', RunTabNLZU(3, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Skip_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_GetAft_No_N_S_1', RunTabNLOO(3, 1, 'GetAft', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_GetBef_No_N_S_1', RunTabNLOO(3, 1, 'GetBef', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_GetFar_No_N_S_1', RunTabNLOO(3, 1, 'GetFar', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_Next_No_N_S_1', RunTabNLOO(3, 1, 'Next', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_PrevIns_No_N_S_1', RunTabNLOO(3, 1, 'PrevIns', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_RangeCur_No_N_S_1', RunTabNLOO(3, 1, 'RangeCur', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_RangeG2_No_N_S_1', RunTabNLOO(3, 1, 'RangeG2', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_RangeHi_No_N_S_1', RunTabNLOO(3, 1, 'RangeHi', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabNL_OO_n3_p1_RangeOth_No_N_S_1', RunTabNLOO(3, 1, 'RangeOth', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabNL_ZU_n3_p1_GetAft_No_N_S_1', RunTabNLZU(3, 1, 'GetAft', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_GetBef_No_N_S_1', RunTabNLZU(3, 1, 'GetBef', 'No', 'N', true, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_GetFar_No_N_S_1', RunTabNLZU(3, 1, 'GetFar', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabNL_ZU_n3_p1_Next_No_N_S_1', RunTabNLZU(3, 1, 'Next', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_PrevIns_No_N_S_1', RunTabNLZU(3, 1, 'PrevIns', 'No', 'N', true, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeCur_No_N_S_1', RunTabNLZU(3, 1, 'RangeCur', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeG2_No_N_S_1', RunTabNLZU(3, 1, 'RangeG2', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeHi_No_N_S_1', RunTabNLZU(3, 1, 'RangeHi', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeOth_No_N_S_1', RunTabNLZU(3, 1, 'RangeOth', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Filter_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n3_p1_RangeCur_No_N_R_1', RunTabNLOO(3, 1, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_RangeG2_No_N_R_1', RunTabNLOO(3, 1, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_RangeHi_No_N_R_1', RunTabNLOO(3, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p1_RangeOth_No_N_R_1', RunTabNLOO(3, 1, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeCur_No_N_R_1', RunTabNLZU(3, 1, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeG2_No_N_R_1', RunTabNLZU(3, 1, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeHi_No_N_R_1', RunTabNLZU(3, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeOth_No_N_R_1', RunTabNLZU(3, 1, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_SecondRow_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_ZU_n3_p1_Clear_No_N_R_2', RunTabNLZU(3, 1, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][0,0][10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Desc_No_N_R_2', RunTabNLZU(3, 1, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2][20,4][10,2]}');
        Check(Observer, 'TabNL_ZU_n3_p1_GetFirst_No_N_R_2', RunTabNLZU(3, 1, 'GetFirst', 'No', 'N', false, 2), 'par1/0 row10 row20 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_Prev_No_N_R_2', RunTabNLZU(3, 1, 'Prev', 'No', 'N', false, 2), 'par1/0 row10 row20 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p1_RangeCur_No_N_R_2', RunTabNLZU(3, 1, 'RangeCur', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(Id: 20|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p1_SetKey_No_N_R_2', RunTabNLZU(3, 1, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure FewRows_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n1_p1_Clear_No_N_R_1', RunTabLFOO(1, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0]}');
        Check(Observer, 'TabLF_OO_n1_p1_Delete_No_N_R_1', RunTabLFOO(1, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n1_p1_GetBef_No_N_R_1', RunTabLFOO(1, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabLF_OO_n2_p1_GetFar_No_N_R_1', RunTabLFOO(2, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n1_p1_KeyBef_No_N_R_1', RunTabLFOO(1, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,2]}');
        Check(Observer, 'TabLF_OO_n1_p1_Next_No_N_R_1', RunTabLFOO(1, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n2_p1_Next_No_N_R_1', RunTabLFOO(2, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}');
        Check(Observer, 'TabLF_OO_n2_p1_RangeHi_No_N_R_1', RunTabLFOO(2, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n1_p1_Clear_No_N_R_1', RunTabLFZU(1, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0][10,2]}');
        Check(Observer, 'TabLF_ZU_n1_p1_Delete_No_N_R_1', RunTabLFZU(1, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n1_p1_GetBef_No_N_R_1', RunTabLFZU(1, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9][10,2]}');
        Check(Observer, 'TabLF_ZU_n2_p1_GetFar_No_N_R_1', RunTabLFZU(2, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Check(Observer, 'TabLF_ZU_n1_p1_KeyBef_No_N_R_1', RunTabLFZU(1, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,2][10,2]}');
        Check(Observer, 'TabLF_ZU_n1_p1_Next_No_N_R_1', RunTabLFZU(1, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n2_p1_Next_No_N_R_1', RunTabLFZU(2, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}');
        Check(Observer, 'TabLF_ZU_n2_p1_RangeHi_No_N_R_1', RunTabLFZU(2, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_ResetClear_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_Clear_No_N_R_1', RunTabLFOO(3, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0]}');
        Check(Observer, 'TabLF_OO_n3_p1_Reset_No_N_R_1', RunTabLFOO(3, 1, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Clear_No_N_R_1', RunTabLFZU(3, 1, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[0,0][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Reset_No_N_R_1', RunTabLFZU(3, 1, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Write_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_Delete_No_N_R_1', RunTabLFOO(3, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_InsAft_No_N_R_1', RunTabLFOO(3, 1, 'InsAft', 'No', 'N', false, 1), 'par1/0 row10 after15.1.1.9(|Id|Yes) post15.1.1.9 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_InsBef_No_N_R_1', RunTabLFOO(3, 1, 'InsBef', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_Ren25_No_N_R_1', RunTabLFOO(3, 1, 'Ren25', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_Ren35_No_N_R_1', RunTabLFOO(3, 1, 'Ren35', 'No', 'N', false, 1), 'par1/0 row10 after35.1.1.2(|Id|Yes) post35.1.1.2 #{p1:[35,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Delete_No_N_R_1', RunTabLFZU(3, 1, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_InsAft_No_N_R_1', RunTabLFZU(3, 1, 'InsAft', 'No', 'N', false, 1), 'par1/0 row10 row15 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][15,9][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_InsBef_No_N_R_1', RunTabLFZU(3, 1, 'InsBef', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Ren25_No_N_R_1', RunTabLFZU(3, 1, 'Ren25', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Ren35_No_N_R_1', RunTabLFZU(3, 1, 'Ren35', 'No', 'N', false, 1), 'par1/0 row10 after35.1.1.2(|Id|Yes) post35.1.1.2 #{p1:[35,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_KeyDirection_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_Desc_No_N_R_1', RunTabLFOO(3, 1, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_DescIns_No_N_R_1', RunTabLFOO(3, 1, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 after5.1.1.9(|Id|No) post5.1.1.9 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_SetKey_No_N_R_1', RunTabLFOO(3, 1, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Desc_No_N_R_1', RunTabLFZU(3, 1, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_DescIns_No_N_R_1', RunTabLFZU(3, 1, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 row5 after5.1.1.9(|Id|No) post5.1.1.9 #{p1:[10,2][5,9]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_No_N_R_1', RunTabLFZU(3, 1, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_NextFind_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_FindLast_No_N_R_1', RunTabLFOO(3, 1, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_OO_n3_p1_Next_No_N_R_1', RunTabLFOO(3, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabLF_OO_n3_p1_PrevIns_No_N_R_1', RunTabLFOO(3, 1, 'PrevIns', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabLF_ZU_n3_p1_FindLast_No_N_R_1', RunTabLFZU(3, 1, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_No_N_R_1', RunTabLFZU(3, 1, 'Next', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_PrevIns_No_N_R_1', RunTabLFZU(3, 1, 'PrevIns', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Assign_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_FldAsg_No_N_R_1', RunTabLFOO(3, 1, 'FldAsg', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,7]}');
        Check(Observer, 'TabLF_OO_n3_p1_Init_No_N_R_1', RunTabLFOO(3, 1, 'Init', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,0]}');
        Check(Observer, 'TabLF_OO_n3_p1_KeyAft_No_N_R_1', RunTabLFOO(3, 1, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_KeyBef_No_N_R_1', RunTabLFOO(3, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_None_No_N_R_1', RunTabLFOO(3, 1, 'None', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_ParAsg_No_N_R_1', RunTabLFOO(3, 1, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_FldAsg_No_N_R_1', RunTabLFZU(3, 1, 'FldAsg', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,7][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Init_No_N_R_1', RunTabLFZU(3, 1, 'Init', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,0][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_KeyAft_No_N_R_1', RunTabLFZU(3, 1, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_KeyBef_No_N_R_1', RunTabLFZU(3, 1, 'KeyBef', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,2][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_None_No_N_R_1', RunTabLFZU(3, 1, 'None', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_ParAsg_No_N_R_1', RunTabLFZU(3, 1, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Get_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_GetAft_No_N_R_1', RunTabLFOO(3, 1, 'GetAft', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabLF_OO_n3_p1_GetBef_No_N_R_1', RunTabLFOO(3, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[5,9]}');
        Check(Observer, 'TabLF_OO_n3_p1_GetFar_No_N_R_1', RunTabLFOO(3, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_No_N_R_1', RunTabLFZU(3, 1, 'GetAft', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_No_N_R_1', RunTabLFZU(3, 1, 'GetBef', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[5,9][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_No_N_R_1', RunTabLFZU(3, 1, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Skip_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_GetAft_No_N_S_1', RunTabLFOO(3, 1, 'GetAft', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_GetBef_No_N_S_1', RunTabLFOO(3, 1, 'GetBef', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_GetFar_No_N_S_1', RunTabLFOO(3, 1, 'GetFar', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_Next_No_N_S_1', RunTabLFOO(3, 1, 'Next', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_PrevIns_No_N_S_1', RunTabLFOO(3, 1, 'PrevIns', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_RangeCur_No_N_S_1', RunTabLFOO(3, 1, 'RangeCur', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_RangeG2_No_N_S_1', RunTabLFOO(3, 1, 'RangeG2', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_RangeHi_No_N_S_1', RunTabLFOO(3, 1, 'RangeHi', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabLF_OO_n3_p1_RangeOth_No_N_S_1', RunTabLFOO(3, 1, 'RangeOth', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetAft_No_N_S_1', RunTabLFZU(3, 1, 'GetAft', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetBef_No_N_S_1', RunTabLFZU(3, 1, 'GetBef', 'No', 'N', true, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFar_No_N_S_1', RunTabLFZU(3, 1, 'GetFar', 'No', 'N', true, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:}');
        Check(Observer, 'TabLF_ZU_n3_p1_Next_No_N_S_1', RunTabLFZU(3, 1, 'Next', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_PrevIns_No_N_S_1', RunTabLFZU(3, 1, 'PrevIns', 'No', 'N', true, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeCur_No_N_S_1', RunTabLFZU(3, 1, 'RangeCur', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeG2_No_N_S_1', RunTabLFZU(3, 1, 'RangeG2', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_No_N_S_1', RunTabLFZU(3, 1, 'RangeHi', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeOth_No_N_S_1', RunTabLFZU(3, 1, 'RangeOth', 'No', 'N', true, 1), 'par1/0 row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_Filter_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p1_RangeCur_No_N_R_1', RunTabLFOO(3, 1, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_RangeG2_No_N_R_1', RunTabLFOO(3, 1, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_RangeHi_No_N_R_1', RunTabLFOO(3, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabLF_OO_n3_p1_RangeOth_No_N_R_1', RunTabLFOO(3, 1, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeCur_No_N_R_1', RunTabLFZU(3, 1, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeG2_No_N_R_1', RunTabLFZU(3, 1, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeHi_No_N_R_1', RunTabLFZU(3, 1, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeOth_No_N_R_1', RunTabLFZU(3, 1, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_SecondRow_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_ZU_n3_p1_Clear_No_N_R_2', RunTabLFZU(3, 1, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][0,0][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Desc_No_N_R_2', RunTabLFZU(3, 1, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2][20,4][10,2]}');
        Check(Observer, 'TabLF_ZU_n3_p1_GetFirst_No_N_R_2', RunTabLFZU(3, 1, 'GetFirst', 'No', 'N', false, 2), 'par1/0 row10 row20 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_Prev_No_N_R_2', RunTabLFZU(3, 1, 'Prev', 'No', 'N', false, 2), 'par1/0 row10 row20 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][10,2][20,4][30,1]}');
        Check(Observer, 'TabLF_ZU_n3_p1_RangeCur_No_N_R_2', RunTabLFZU(3, 1, 'RangeCur', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(Id: 20|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Check(Observer, 'TabLF_ZU_n3_p1_SetKey_No_N_R_2', RunTabLFZU(3, 1, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure SecondPass_TabNL_OO()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_n1_p2_Clear_No_N_R_1', RunTabNLOO(1, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_Clear_No_N_S_1', RunTabNLOO(1, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_Clear_No_N_R_2', RunTabNLOO(1, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[0,0]}');
        Check(Observer, 'TabNL_OO_n2_p2_Clear_No_N_R_1', RunTabNLOO(2, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[0,0]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Clear_No_N_S_1', RunTabNLOO(2, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Clear_No_N_R_2', RunTabNLOO(2, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[0,0]}');
        Check(Observer, 'TabNL_OO_n3_p2_Clear_No_N_R_1', RunTabNLOO(3, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[0,0]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_Delete_No_N_R_1', RunTabNLOO(3, 2, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row20 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2]}{p2:[20,4]}');
        Check(Observer, 'TabNL_OO_n1_p2_Desc_No_N_R_1', RunTabNLOO(1, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_Desc_No_N_R_2', RunTabNLOO(1, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Desc_No_N_R_1', RunTabNLOO(2, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Desc_No_N_R_2', RunTabNLOO(2, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_Desc_No_N_R_1', RunTabNLOO(3, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_DescIns_No_N_R_1', RunTabNLOO(3, 2, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 after5.1.1.9(|Id|No) par2/5 row5 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[5,9]}');
        Check(Observer, 'TabNL_OO_n1_p2_FindLast_No_N_R_1', RunTabNLOO(1, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_FindLast_No_N_R_1', RunTabNLOO(2, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_FindLast_No_N_R_1', RunTabNLOO(3, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[30,1]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_GetFar_No_N_R_1', RunTabNLOO(3, 2, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[30,1]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_KeyAft_No_N_R_1', RunTabNLOO(1, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[25,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_KeyAft_No_N_R_1', RunTabNLOO(2, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[25,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_KeyAft_No_N_R_1', RunTabNLOO(3, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[25,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_Next_No_N_R_1', RunTabNLOO(1, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Next_No_N_R_1', RunTabNLOO(2, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_Next_No_N_R_1', RunTabNLOO(3, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_None_No_N_R_1', RunTabNLOO(1, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_None_No_N_R_1', RunTabNLOO(2, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_None_No_N_R_1', RunTabNLOO(3, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_ParAsg_No_N_R_1', RunTabNLOO(1, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after10.9.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_ParAsg_No_N_R_1', RunTabNLOO(2, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeCur_No_N_R_1', RunTabNLOO(1, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeCur_No_N_R_1', RunTabNLOO(2, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_RangeCur_No_N_R_1', RunTabNLOO(3, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeG2_No_N_R_1', RunTabNLOO(1, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeG2_No_N_R_1', RunTabNLOO(2, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_RangeG2_No_N_R_1', RunTabNLOO(3, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeHi_No_N_R_1', RunTabNLOO(1, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeHi_No_N_R_2', RunTabNLOO(1, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeHi_No_N_R_1', RunTabNLOO(2, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeHi_No_N_R_2', RunTabNLOO(2, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_RangeHi_No_N_R_1', RunTabNLOO(3, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) par2/30 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeLink_No_N_R_1', RunTabNLOO(1, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeLink_No_N_S_1', RunTabNLOO(1, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeLink_No_N_R_2', RunTabNLOO(1, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(ParentId: 2|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeLink_No_N_R_1', RunTabNLOO(2, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeLink_No_N_S_1', RunTabNLOO(2, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeLink_No_N_R_2', RunTabNLOO(2, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after10.1.1.2(ParentId: 2|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_RangeLink_No_N_R_1', RunTabNLOO(3, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_RangeOth_No_N_R_1', RunTabNLOO(1, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_RangeOth_No_N_R_1', RunTabNLOO(2, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_RangeOth_No_N_R_1', RunTabNLOO(3, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Flag: Yes|Id|Yes) par2/30 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_Reset_No_N_R_1', RunTabNLOO(1, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_Reset_No_N_S_1', RunTabNLOO(1, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_Reset_No_N_R_2', RunTabNLOO(1, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Reset_No_N_R_1', RunTabNLOO(2, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Reset_No_N_S_1', RunTabNLOO(2, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_Reset_No_N_R_2', RunTabNLOO(2, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_Reset_No_N_R_1', RunTabNLOO(3, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_SetKey_No_N_R_1', RunTabNLOO(1, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n1_p2_SetKey_No_N_R_2', RunTabNLOO(1, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_SetKey_No_N_R_1', RunTabNLOO(2, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n2_p2_SetKey_No_N_R_2', RunTabNLOO(2, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_OO_n3_p2_SetKey_No_N_R_1', RunTabNLOO(3, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) par2/20 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure SecondPass_TabNL_ZU()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_ZU_n1_p2_Clear_No_N_R_1', RunTabNLZU(1, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[0,0][10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Clear_No_N_S_1', RunTabNLZU(1, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Clear_No_N_R_2', RunTabNLZU(1, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[0,0][10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Clear_No_N_R_1', RunTabNLZU(2, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[0,0][10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Clear_No_N_S_1', RunTabNLZU(2, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Clear_No_N_R_2', RunTabNLZU(2, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][0,0][10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_Clear_No_N_R_1', RunTabNLZU(3, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[0,0][10,2][20,4][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p2_Delete_No_N_R_1', RunTabNLZU(3, 2, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) par2/30 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}{p2:[20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Desc_No_N_R_1', RunTabNLZU(1, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Desc_No_N_R_2', RunTabNLZU(1, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Desc_No_N_R_1', RunTabNLZU(2, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Desc_No_N_R_2', RunTabNLZU(2, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 after10.1.1.2(|Id|No) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4][10,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_Desc_No_N_R_1', RunTabNLZU(3, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p2_DescIns_No_N_R_1', RunTabNLZU(3, 2, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 row5 after5.1.1.9(|Id|No) par2/5 row5 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][5,9]}{p2:[5,9][10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_FindLast_No_N_R_1', RunTabNLZU(1, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_FindLast_No_N_R_1', RunTabNLZU(2, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_FindLast_No_N_R_1', RunTabNLZU(3, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n3_p2_GetFar_No_N_R_1', RunTabNLZU(3, 2, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_KeyAft_No_N_R_1', RunTabNLZU(1, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[25,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_KeyAft_No_N_R_1', RunTabNLZU(2, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[25,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_KeyAft_No_N_R_1', RunTabNLZU(3, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Next_No_N_R_1', RunTabNLZU(1, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Next_No_N_R_1', RunTabNLZU(2, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_Next_No_N_R_1', RunTabNLZU(3, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_None_No_N_R_1', RunTabNLZU(1, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_None_No_N_R_1', RunTabNLZU(2, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_None_No_N_R_1', RunTabNLZU(3, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_ParAsg_No_N_R_1', RunTabNLZU(1, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after10.9.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_ParAsg_No_N_R_1', RunTabNLZU(2, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeCur_No_N_R_1', RunTabNLZU(1, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeCur_No_N_R_1', RunTabNLZU(2, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_RangeCur_No_N_R_1', RunTabNLZU(3, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeG2_No_N_R_1', RunTabNLZU(1, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeG2_No_N_R_1', RunTabNLZU(2, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_RangeG2_No_N_R_1', RunTabNLZU(3, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeHi_No_N_R_1', RunTabNLZU(1, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeHi_No_N_R_2', RunTabNLZU(1, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(Id: 25..99|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeHi_No_N_R_1', RunTabNLZU(2, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeHi_No_N_R_2', RunTabNLZU(2, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(Id: 25..99|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_RangeHi_No_N_R_1', RunTabNLZU(3, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeLink_No_N_R_1', RunTabNLZU(1, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeLink_No_N_S_1', RunTabNLZU(1, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeLink_No_N_R_2', RunTabNLZU(1, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(ParentId: 2|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeLink_No_N_R_1', RunTabNLZU(2, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeLink_No_N_S_1', RunTabNLZU(2, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeLink_No_N_R_2', RunTabNLZU(2, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(ParentId: 2|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_RangeLink_No_N_R_1', RunTabNLZU(3, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_RangeOth_No_N_R_1', RunTabNLZU(1, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_RangeOth_No_N_R_1', RunTabNLZU(2, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_RangeOth_No_N_R_1', RunTabNLZU(3, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Reset_No_N_R_1', RunTabNLZU(1, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Reset_No_N_S_1', RunTabNLZU(1, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_Reset_No_N_R_2', RunTabNLZU(1, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Reset_No_N_R_1', RunTabNLZU(2, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Reset_No_N_S_1', RunTabNLZU(2, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_Reset_No_N_R_2', RunTabNLZU(2, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_Reset_No_N_R_1', RunTabNLZU(3, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) par2/30 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}{p2:[10,2][20,4][30,1]}');
        Check(Observer, 'TabNL_ZU_n1_p2_SetKey_No_N_R_1', RunTabNLZU(1, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) par2/10 row10 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n1_p2_SetKey_No_N_R_2', RunTabNLZU(1, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row10 after10.1.1.2(|Val|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[10,2]}');
        Check(Observer, 'TabNL_ZU_n2_p2_SetKey_No_N_R_1', RunTabNLZU(2, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n2_p2_SetKey_No_N_R_2', RunTabNLZU(2, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) par2/20 row10 row20 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2][20,4]}{p2:[10,2][20,4]}');
        Check(Observer, 'TabNL_ZU_n3_p2_SetKey_No_N_R_1', RunTabNLZU(3, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) par2/20 row10 row20 row30 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4]}{p2:[10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure LinkDropped_TabLF_OO()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n1_p2_Clear_No_N_R_1', RunTabLFOO(1, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[0,0]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Clear_No_N_S_1', RunTabLFOO(1, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Clear_No_N_R_2', RunTabLFOO(1, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[0,0]}');
        Check(Observer, 'TabLF_OO_n2_p2_Clear_No_N_R_1', RunTabLFOO(2, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[0,0]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Clear_No_N_S_1', RunTabLFOO(2, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Clear_No_N_R_2', RunTabLFOO(2, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after10.1.1.2(|Id|Yes) post10.1.1.2 #{p1:[10,2]}{p2:[0,0]}');
        Check(Observer, 'TabLF_OO_n3_p2_Clear_No_N_R_1', RunTabLFOO(3, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[0,0]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeLink_No_N_R_1', RunTabLFOO(1, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeLink_No_N_S_1', RunTabLFOO(1, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeLink_No_N_R_2', RunTabLFOO(1, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(ParentId: 2|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeLink_No_N_R_1', RunTabLFOO(2, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeLink_No_N_S_1', RunTabLFOO(2, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeLink_No_N_R_2', RunTabLFOO(2, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(ParentId: 2|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_RangeLink_No_N_R_1', RunTabLFOO(3, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Reset_No_N_R_1', RunTabLFOO(1, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after110.2.1.2(|Id|Yes) par2/110 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Reset_No_N_S_1', RunTabLFOO(1, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 after110.2.1.2(|Id|Yes) par2/110 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Reset_No_N_R_2', RunTabLFOO(1, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Reset_No_N_R_1', RunTabLFOO(2, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Reset_No_N_S_1', RunTabLFOO(2, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Reset_No_N_R_2', RunTabLFOO(2, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_Reset_No_N_R_1', RunTabLFOO(3, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure SecondPass_TabLF_OO()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_n3_p2_Delete_No_N_R_1', RunTabLFOO(3, 2, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Desc_No_N_R_1', RunTabLFOO(1, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Desc_No_N_R_2', RunTabLFOO(1, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|No) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Desc_No_N_R_1', RunTabLFOO(2, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Desc_No_N_R_2', RunTabLFOO(2, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after110.2.1.2(|Id|No) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_Desc_No_N_R_1', RunTabLFOO(3, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_DescIns_No_N_R_1', RunTabLFOO(3, 2, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 after5.1.1.9(|Id|No) par2/5 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_FindLast_No_N_R_1', RunTabLFOO(1, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_FindLast_No_N_R_1', RunTabLFOO(2, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[20,4]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_FindLast_No_N_R_1', RunTabLFOO(3, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[30,1]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_GetFar_No_N_R_1', RunTabLFOO(3, 2, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[30,1]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_KeyAft_No_N_R_1', RunTabLFOO(1, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[25,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_KeyAft_No_N_R_1', RunTabLFOO(2, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[25,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_KeyAft_No_N_R_1', RunTabLFOO(3, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[25,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_Next_No_N_R_1', RunTabLFOO(1, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_Next_No_N_R_1', RunTabLFOO(2, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[20,4]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_Next_No_N_R_1', RunTabLFOO(3, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[20,4]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_None_No_N_R_1', RunTabLFOO(1, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_None_No_N_R_1', RunTabLFOO(2, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_None_No_N_R_1', RunTabLFOO(3, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_ParAsg_No_N_R_1', RunTabLFOO(1, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after10.9.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_ParAsg_No_N_R_1', RunTabLFOO(2, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeCur_No_N_R_1', RunTabLFOO(1, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeCur_No_N_R_1', RunTabLFOO(2, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_RangeCur_No_N_R_1', RunTabLFOO(3, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeG2_No_N_R_1', RunTabLFOO(1, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeG2_No_N_R_1', RunTabLFOO(2, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_RangeG2_No_N_R_1', RunTabLFOO(3, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeHi_No_N_R_1', RunTabLFOO(1, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeHi_No_N_R_2', RunTabLFOO(1, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(Id: 25..99|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeHi_No_N_R_1', RunTabLFOO(2, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeHi_No_N_R_2', RunTabLFOO(2, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after110.2.1.2(Id: 25..99|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_RangeHi_No_N_R_1', RunTabLFOO(3, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Id: 25..99|Id|Yes) par2/30 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_RangeOth_No_N_R_1', RunTabLFOO(1, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_RangeOth_No_N_R_1', RunTabLFOO(2, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_RangeOth_No_N_R_1', RunTabLFOO(3, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(Flag: Yes|Id|Yes) par2/30 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_SetKey_No_N_R_1', RunTabLFOO(1, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n1_p2_SetKey_No_N_R_2', RunTabLFOO(1, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Val|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_SetKey_No_N_R_1', RunTabLFOO(2, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n2_p2_SetKey_No_N_R_2', RunTabLFOO(2, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 after120.2.0.4(|Val|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_OO_n3_p2_SetKey_No_N_R_1', RunTabLFOO(3, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Val|Yes) par2/20 row110 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure LinkDropped_TabLF_ZU()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_ZU_n1_p2_Clear_No_N_R_1', RunTabLFZU(1, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 row110 after110.2.1.2(|Id|Yes) par2/110 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[0,0][10,2][110,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Clear_No_N_S_1', RunTabLFZU(1, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 row10 row110 after110.2.1.2(|Id|Yes) par2/110 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2][110,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Clear_No_N_R_2', RunTabLFZU(1, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 row10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[0,0][10,2][110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Clear_No_N_R_1', RunTabLFZU(2, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row110 row120 after120.2.0.4(|Id|Yes) par2/120 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[0,0][10,2][20,4][110,2][120,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Clear_No_N_S_1', RunTabLFZU(2, 2, 'Clear', 'No', 'N', true, 1), 'par1/0 row10 row10 row20 row110 row120 after120.2.0.4(|Id|Yes) par2/120 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4][110,2][120,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Clear_No_N_R_2', RunTabLFZU(2, 2, 'Clear', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 row20 row110 row120 after120.2.0.4(|Id|Yes) par2/120 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][0,0][10,2][20,4][110,2][120,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_Clear_No_N_R_1', RunTabLFZU(3, 2, 'Clear', 'No', 'N', false, 1), 'par1/0 row10 row10 row20 row30 row110 row120 row130 after130.2.1.1(|Id|Yes) par2/130 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[0,0][10,2][20,4][30,1][110,2][120,4][130,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeLink_No_N_R_1', RunTabLFZU(1, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeLink_No_N_S_1', RunTabLFZU(1, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeLink_No_N_R_2', RunTabLFZU(1, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(ParentId: 2|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeLink_No_N_R_1', RunTabLFZU(2, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeLink_No_N_S_1', RunTabLFZU(2, 2, 'RangeLink', 'No', 'N', true, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeLink_No_N_R_2', RunTabLFZU(2, 2, 'RangeLink', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(ParentId: 2|Id|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_RangeLink_No_N_R_1', RunTabLFZU(3, 2, 'RangeLink', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(ParentId: 2|Id|Yes) par2/10 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Reset_No_N_R_1', RunTabLFZU(1, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 row110 after110.2.1.2(|Id|Yes) par2/110 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2][110,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Reset_No_N_S_1', RunTabLFZU(1, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 row110 after110.2.1.2(|Id|Yes) par2/110 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[110,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Reset_No_N_R_2', RunTabLFZU(1, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Reset_No_N_R_1', RunTabLFZU(2, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 row20 row110 row120 after120.2.0.4(|Id|Yes) par2/120 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4][110,2][120,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Reset_No_N_S_1', RunTabLFZU(2, 2, 'Reset', 'No', 'N', true, 1), 'par1/0 row10 row20 row110 row120 after120.2.0.4(|Id|Yes) par2/120 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[20,4][110,2][120,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Reset_No_N_R_2', RunTabLFZU(2, 2, 'Reset', 'No', 'N', false, 2), 'par1/0 row10 row20 row110 row120 after120.2.0.4(|Id|Yes) par2/120 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4][110,2][120,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_Reset_No_N_R_1', RunTabLFZU(3, 2, 'Reset', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 row110 row120 row130 after130.2.1.1(|Id|Yes) par2/130 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][20,4][30,1][110,2][120,4][130,1]}{p2:[110,2][120,4][130,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure SecondPass_TabLF_ZU()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_ZU_n3_p2_Delete_No_N_R_1', RunTabLFZU(3, 2, 'Delete', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][20,4][30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Desc_No_N_R_1', RunTabLFZU(1, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Desc_No_N_R_2', RunTabLFZU(1, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|No) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Desc_No_N_R_1', RunTabLFZU(2, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Desc_No_N_R_2', RunTabLFZU(2, 2, 'Desc', 'No', 'N', false, 2), 'par1/0 row10 row20 row10 after10.1.1.2(|Id|No) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4][10,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_Desc_No_N_R_1', RunTabLFZU(3, 2, 'Desc', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) par2/10 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n3_p2_DescIns_No_N_R_1', RunTabLFZU(3, 2, 'DescIns', 'No', 'N', false, 1), 'par1/0 row10 row5 after5.1.1.9(|Id|No) par2/5 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][5,9]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_FindLast_No_N_R_1', RunTabLFZU(1, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_FindLast_No_N_R_1', RunTabLFZU(2, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_FindLast_No_N_R_1', RunTabLFZU(3, 2, 'FindLast', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n3_p2_GetFar_No_N_R_1', RunTabLFZU(3, 2, 'GetFar', 'No', 'N', false, 1), 'par1/0 row10 after30.1.1.1(|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_KeyAft_No_N_R_1', RunTabLFZU(1, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[25,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_KeyAft_No_N_R_1', RunTabLFZU(2, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 after25.1.1.2(|Id|Yes) par2/25 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[25,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_KeyAft_No_N_R_1', RunTabLFZU(3, 2, 'KeyAft', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[25,2][30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_Next_No_N_R_1', RunTabLFZU(1, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_Next_No_N_R_1', RunTabLFZU(2, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 after20.1.0.4(|Id|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_Next_No_N_R_1', RunTabLFZU(3, 2, 'Next', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[20,4][30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_None_No_N_R_1', RunTabLFZU(1, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_None_No_N_R_1', RunTabLFZU(2, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_None_No_N_R_1', RunTabLFZU(3, 2, 'None', 'No', 'N', false, 1), 'par1/0 row10 row20 row30 after30.1.1.1(|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][20,4][30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_ParAsg_No_N_R_1', RunTabLFZU(1, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 after10.9.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_ParAsg_No_N_R_1', RunTabLFZU(2, 2, 'ParAsg', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Id|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeCur_No_N_R_1', RunTabLFZU(1, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeCur_No_N_R_1', RunTabLFZU(2, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_RangeCur_No_N_R_1', RunTabLFZU(3, 2, 'RangeCur', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 10|Id|Yes) par2/10 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeG2_No_N_R_1', RunTabLFZU(1, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeG2_No_N_R_1', RunTabLFZU(2, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_RangeG2_No_N_R_1', RunTabLFZU(3, 2, 'RangeG2', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeHi_No_N_R_1', RunTabLFZU(1, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeHi_No_N_R_2', RunTabLFZU(1, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(Id: 25..99|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeHi_No_N_R_1', RunTabLFZU(2, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Id: 25..99|Id|Yes) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeHi_No_N_R_2', RunTabLFZU(2, 2, 'RangeHi', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(Id: 25..99|Id|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_RangeHi_No_N_R_1', RunTabLFZU(3, 2, 'RangeHi', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Id: 25..99|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_RangeOth_No_N_R_1', RunTabLFZU(1, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_RangeOth_No_N_R_1', RunTabLFZU(2, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(Flag: Yes|Id|Yes) par2/10 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_RangeOth_No_N_R_1', RunTabLFZU(3, 2, 'RangeOth', 'No', 'N', false, 1), 'par1/0 row10 row30 after30.1.1.1(Flag: Yes|Id|Yes) par2/30 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][30,1]}{p2:[110,2][120,4][130,1]}');
        Check(Observer, 'TabLF_ZU_n1_p2_SetKey_No_N_R_1', RunTabLFZU(1, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 after10.1.1.2(|Val|Yes) par2/10 row110 after110.2.1.2(|Id|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n1_p2_SetKey_No_N_R_2', RunTabLFZU(1, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 after10.1.1.2(|Id|Yes) par2/10 row110 after110.2.1.2(|Val|Yes) post110.2.1.2 #{p1:[10,2]}{p2:[110,2]}');
        Check(Observer, 'TabLF_ZU_n2_p2_SetKey_No_N_R_1', RunTabLFZU(2, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n2_p2_SetKey_No_N_R_2', RunTabLFZU(2, 2, 'SetKey', 'No', 'N', false, 2), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) par2/20 row110 row120 after120.2.0.4(|Id|Yes) post120.2.0.4 #{p1:[10,2][20,4]}{p2:[110,2][120,4]}');
        Check(Observer, 'TabLF_ZU_n3_p2_SetKey_No_N_R_1', RunTabLFZU(3, 2, 'SetKey', 'No', 'N', false, 1), 'par1/0 row10 row20 after20.1.0.4(|Val|Yes) par2/20 row110 row120 row130 after130.2.1.1(|Id|Yes) post130.2.1.1 #{p1:[10,2][20,4]}{p2:[110,2][120,4][130,1]}');
        Observer.Verify();
    end;

    local procedure RunTextOO(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 Text OO M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, false);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextZU(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 Text ZU M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, false);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextZO(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 Text ZO M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, false);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOO(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 TabNL OO M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, false);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLZU(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 TabNL ZU M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, false);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLZO(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 TabNL ZO M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, false);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOO(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 TabLF OO M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, true);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFZU(Rows: Integer; Parents: Integer; Body: Text; Change: Text; Order: Text; Skip: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R9 Set";
        V: XmlPort "REC FG1 R9 TabLF ZU M";
        Blob: Record "REC FG1 R9 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents, true);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, Order, Skip, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure Check(var Observer: Codeunit "Probe Observer"; CellName: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(CellName, Got);
        Observer.Expect(CellName, Want);
    end;
}
