// Area: the rows an XmlPort table element reads while its OnAfterGetRecord changes the element's record variable (export),
//   for shapes beside codeunit "REC FG1 R9 Moved Row Tests". Measured:
//   - Mark and MarkedOnly(true): the walk reads the marked rows from the position the record has then.
//   - A temporary element (filled in OnPreXmlItem or before the export): Get, Next, key and field assignment, filter,
//     Reset, SetCurrentKey, Ascending(false), inserts, and delete or modify of the next row act on the next read.
//   - A filter group 1 set that another (database) variable makes also applies to a temporary element's record.
//   - An element over Integer: assigning Number, Get, Next, filters and Reset move the walk. After Reset the walk runs on
//     past the SourceTableView; the Error of the 31st call reaches the caller with the text "Could not process node C. ..."
//   - currXMLport.Break() in OnPreXmlItem: the OnBeforePassVariable of the following sibling text element does not run in
//     that pass. A key or direction set in the first pass is not there in the second pass.
//   - A linked element with its own SourceTableView (where, sorting, order(descending)).
// Test names: rule or shape _ body _ element position. Cell names: element (Text: below a text element; TabNL: below a
//   table element, no LinkTable; TabLF: LinkTable and LinkFields) _ MinOccurs and MaxOccurs (O = Once; O, U = Once,
//   Unbounded) _ variant (db: table rows; Pre, Before: temporary rows filled in OnPreXmlItem or before the export; int:
//   Integer; NoView, ValPos, ByVal, DescV: the SourceTableView, see the xmlport) _ body of OnAfterGetRecord (see procedure
//   Move) _ group 1 set change in the same body (see Change; No: none) _ p the parent row whose OnPreXmlItem sets the key
//   or direction and breaks (12: sets in pass 1, breaks in pass 2; 0: none) _ b Break (1) _ at the call of
//   OnAfterGetRecord that runs the body. Rows: Id 10, 20, 30, 40; Val 2, 4, 1, 3; Flag is false in row 20 (row 10 for
//   ByVal, row 30 for DescV).
// The value: "row" + id per OnAfterGetRecord, "par" + parent id / held id in the parent trigger, "pre" + pass(current key|
//   ascending) in OnPreXmlItem, "after" + the record after the element as Id.ParentId.Flag.Val(filters|current key|
//   ascending), "post" + the record in OnPostXmlPort, "#", the document ([Id,Val] per element written, {p1:...} per parent
//   row).
// BC versions: each value was measured equal on 28.5 and 29.0; the asserted form runs on 28.5 (standalone app).

table 63335 "REC FG1 R10 Row"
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

table 63337 "REC FG1 R10 Par"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 63339 "REC FG1 R10 Blob"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63336 "REC FG1 R10 Set"
{
    SingleInstance = true;

    var
        A: Record "REC FG1 R10 Row";
        B: Record "REC FG1 R10 Row";
        Dirty: Boolean;
        Calls: Integer;
        Seen: Text;

    procedure Reset(Parents: Integer; FalseRow: Integer)
    var
        R: Record "REC FG1 R10 Row";
        P: Record "REC FG1 R10 Par";
        I: Integer;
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
        for I := 1 to 4 do
            Row(R, I * 10, I <> FalseRow, Val(I));
        for I := 1 to Parents do begin
            P.Id := I;
            P.Insert();
        end;
        Calls := 0;
        Seen := '';
    end;

    procedure Val(I: Integer): Integer
    begin
        case I of
            1:
                exit(2);
            2:
                exit(4);
            3:
                exit(1);
            4:
                exit(3);
        end;
    end;

    local procedure Row(var R: Record "REC FG1 R10 Row"; Id: Integer; Flag: Boolean; V: Integer)
    begin
        R.Init();
        R.Id := Id;
        R.ParentId := 1;
        R.Flag := Flag;
        R.Val := V;
        R.Insert();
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

    procedure Document(var Blob: Record "REC FG1 R10 Blob" temporary): Text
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

xmlport 63350 "REC FG1 R10 Text OO M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        Cur: Integer;
    begin
        case Body of
            'MarkTwo':
                begin
                    Cur := C.Id;
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'MarkStay':
                begin
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                end;
            'MarkAhead':
                begin
                    Cur := C.Id;
                    C.Get(30);
                    C.Mark(true);
                    C.Get(40);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
        end;
    end;
}

xmlport 63351 "REC FG1 R10 Text OU M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        Cur: Integer;
    begin
        case Body of
            'MarkTwo':
                begin
                    Cur := C.Id;
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'MarkStay':
                begin
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                end;
            'MarkAhead':
                begin
                    Cur := C.Id;
                    C.Get(30);
                    C.Mark(true);
                    C.Get(40);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
        end;
    end;
}

xmlport 63352 "REC FG1 R10 TabNL OO M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        Cur: Integer;
    begin
        case Body of
            'MarkTwo':
                begin
                    Cur := C.Id;
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'MarkStay':
                begin
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                end;
            'MarkAhead':
                begin
                    Cur := C.Id;
                    C.Get(30);
                    C.Mark(true);
                    C.Get(40);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
        end;
    end;
}

xmlport 63353 "REC FG1 R10 TabNL OU M"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        Cur: Integer;
    begin
        case Body of
            'MarkTwo':
                begin
                    Cur := C.Id;
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'MarkStay':
                begin
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                end;
            'MarkAhead':
                begin
                    Cur := C.Id;
                    C.Get(30);
                    C.Mark(true);
                    C.Get(40);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
        end;
    end;
}

xmlport 63354 "REC FG1 R10 Text OO TP"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                UseTemporary = true;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnPreXmlItem()
                begin
                    Fill();
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    procedure Fill()
    var
        S: Codeunit "REC FG1 R10 Set";
        I: Integer;
    begin
        C.Reset();
        C.DeleteAll();
        for I := 1 to 4 do begin
            C.Init();
            C.Id := I * 10;
            C.ParentId := 1;
            C.Flag := I <> 2;
            C.Val := S.Val(I);
            C.Insert();
        end;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        T: Record "REC FG1 R10 Row" temporary;
        Cur: Integer;
    begin
        case Body of
            'Get':
                if C.Get(30) then;
            'Next':
                if C.Next() = 0 then;
            'KeyAsg':
                C.Id := 25;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'Filter':
                C.SetRange(Id, 25, 99);
            'Reset':
                C.Reset();
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'InsAhead', 'InsBehind':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Init();
                    if Body = 'InsAhead' then
                        T.Id := 25
                    else
                        T.Id := 5;
                    T.Val := 9;
                    T.Flag := true;
                    T.Insert();
                end;
            'InsOwn':
                begin
                    C.Id := 25;
                    C.Val := 9;
                    C.Insert();
                end;
            'DelNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Delete();
                end;
            'ModNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Val := 8;
                    T.Modify();
                end;
        end;
    end;
}

xmlport 63355 "REC FG1 R10 Text OU TB"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                UseTemporary = true;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    procedure Fill()
    var
        S: Codeunit "REC FG1 R10 Set";
        I: Integer;
    begin
        C.Reset();
        C.DeleteAll();
        for I := 1 to 4 do begin
            C.Init();
            C.Id := I * 10;
            C.ParentId := 1;
            C.Flag := I <> 2;
            C.Val := S.Val(I);
            C.Insert();
        end;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        T: Record "REC FG1 R10 Row" temporary;
        Cur: Integer;
    begin
        case Body of
            'Get':
                if C.Get(30) then;
            'Next':
                if C.Next() = 0 then;
            'KeyAsg':
                C.Id := 25;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'Filter':
                C.SetRange(Id, 25, 99);
            'Reset':
                C.Reset();
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'InsAhead', 'InsBehind':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Init();
                    if Body = 'InsAhead' then
                        T.Id := 25
                    else
                        T.Id := 5;
                    T.Val := 9;
                    T.Flag := true;
                    T.Insert();
                end;
            'InsOwn':
                begin
                    C.Id := 25;
                    C.Val := 9;
                    C.Insert();
                end;
            'DelNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Delete();
                end;
            'ModNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Val := 8;
                    T.Modify();
                end;
        end;
    end;
}

xmlport 63356 "REC FG1 R10 TabNL OO TB"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                UseTemporary = true;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    procedure Fill()
    var
        S: Codeunit "REC FG1 R10 Set";
        I: Integer;
    begin
        C.Reset();
        C.DeleteAll();
        for I := 1 to 4 do begin
            C.Init();
            C.Id := I * 10;
            C.ParentId := 1;
            C.Flag := I <> 2;
            C.Val := S.Val(I);
            C.Insert();
        end;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        T: Record "REC FG1 R10 Row" temporary;
        Cur: Integer;
    begin
        case Body of
            'Get':
                if C.Get(30) then;
            'Next':
                if C.Next() = 0 then;
            'KeyAsg':
                C.Id := 25;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'Filter':
                C.SetRange(Id, 25, 99);
            'Reset':
                C.Reset();
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'InsAhead', 'InsBehind':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Init();
                    if Body = 'InsAhead' then
                        T.Id := 25
                    else
                        T.Id := 5;
                    T.Val := 9;
                    T.Flag := true;
                    T.Insert();
                end;
            'InsOwn':
                begin
                    C.Id := 25;
                    C.Val := 9;
                    C.Insert();
                end;
            'DelNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Delete();
                end;
            'ModNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Val := 8;
                    T.Modify();
                end;
        end;
    end;
}

xmlport 63357 "REC FG1 R10 TabNL OU TP"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                UseTemporary = true;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnPreXmlItem()
                begin
                    Fill();
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    procedure Fill()
    var
        S: Codeunit "REC FG1 R10 Set";
        I: Integer;
    begin
        C.Reset();
        C.DeleteAll();
        for I := 1 to 4 do begin
            C.Init();
            C.Id := I * 10;
            C.ParentId := 1;
            C.Flag := I <> 2;
            C.Val := S.Val(I);
            C.Insert();
        end;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
        T: Record "REC FG1 R10 Row" temporary;
        Cur: Integer;
    begin
        case Body of
            'Get':
                if C.Get(30) then;
            'Next':
                if C.Next() = 0 then;
            'KeyAsg':
                C.Id := 25;
            'FldAsg':
                begin
                    C.Flag := not C.Flag;
                    C.Val := 7;
                end;
            'Filter':
                C.SetRange(Id, 25, 99);
            'Reset':
                C.Reset();
            'SetKey':
                C.SetCurrentKey(Val);
            'Desc':
                C.Ascending(false);
            'InsAhead', 'InsBehind':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Init();
                    if Body = 'InsAhead' then
                        T.Id := 25
                    else
                        T.Id := 5;
                    T.Val := 9;
                    T.Flag := true;
                    T.Insert();
                end;
            'InsOwn':
                begin
                    C.Id := 25;
                    C.Val := 9;
                    C.Insert();
                end;
            'DelNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Delete();
                end;
            'ModNext':
                begin
                    T.Copy(C, true);
                    T.Reset();
                    T.Get(C.Id + 10);
                    T.Val := 8;
                    T.Modify();
                end;
        end;
    end;
}

xmlport 63358 "REC FG1 R10 Text OO I"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; Integer)
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                SourceTableView = sorting(Number) where(Number = filter(1 .. 4));
                fieldelement(I; C.Number) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Number));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(Format(C.Number));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'AsgAhead':
                C.Number := 3;
            'AsgBehind':
                C.Number := 0;
            'AsgOut':
                C.Number := 10;
            'Filter':
                C.SetRange(Number, 3, 4);
            'FilterWide':
                C.SetRange(Number, 1, 6);
            'FiltCur':
                C.SetRange(Number, C.Number);
            'Reset':
                C.Reset();
            'Next':
                if C.Next() = 0 then;
            'Get':
                if C.Get(3) then;
            'GetOut':
                if C.Get(7) then;
        end;
    end;
}

xmlport 63359 "REC FG1 R10 Text OU I"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; Integer)
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                SourceTableView = sorting(Number) where(Number = filter(1 .. 4));
                fieldelement(I; C.Number) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Number));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(Format(C.Number));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'AsgAhead':
                C.Number := 3;
            'AsgBehind':
                C.Number := 0;
            'AsgOut':
                C.Number := 10;
            'Filter':
                C.SetRange(Number, 3, 4);
            'FilterWide':
                C.SetRange(Number, 1, 6);
            'FiltCur':
                C.SetRange(Number, C.Number);
            'Reset':
                C.Reset();
            'Next':
                if C.Next() = 0 then;
            'Get':
                if C.Get(3) then;
            'GetOut':
                if C.Get(7) then;
        end;
    end;
}

xmlport 63360 "REC FG1 R10 TabNL OU I"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; Integer)
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                SourceTableView = sorting(Number) where(Number = filter(1 .. 4));
                fieldelement(I; C.Number) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Number));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Number));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(Format(C.Number));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'AsgAhead':
                C.Number := 3;
            'AsgBehind':
                C.Number := 0;
            'AsgOut':
                C.Number := 10;
            'Filter':
                C.SetRange(Number, 3, 4);
            'FilterWide':
                C.SetRange(Number, 1, 6);
            'FiltCur':
                C.SetRange(Number, C.Number);
            'Reset':
                C.Reset();
            'Next':
                if C.Next() = 0 then;
            'Get':
                if C.Get(3) then;
            'GetOut':
                if C.Get(7) then;
        end;
    end;
}

xmlport 63361 "REC FG1 R10 TabNL OO P"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R10 Set";
                    KeyPass: Integer;
                    BreakPass: Integer;
                begin
                    S.Add('pre' + Format(P.Id) + '(' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                    KeyPass := PassAt;
                    BreakPass := PassAt;
                    if PassAt = 12 then begin
                        KeyPass := 1;
                        BreakPass := 2;
                    end;
                    if P.Id = KeyPass then
                        case Body of
                            'SetKey':
                                C.SetCurrentKey(Val);
                            'Desc':
                                C.Ascending(false);
                        end;
                    if (P.Id = BreakPass) and ((DoBreak) or (PassAt = 12)) then
                        currXMLport.Break();
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'Unused':
                ;
        end;
    end;
}

xmlport 63362 "REC FG1 R10 TabNL OU P"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R10 Set";
                    KeyPass: Integer;
                    BreakPass: Integer;
                begin
                    S.Add('pre' + Format(P.Id) + '(' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                    KeyPass := PassAt;
                    BreakPass := PassAt;
                    if PassAt = 12 then begin
                        KeyPass := 1;
                        BreakPass := 2;
                    end;
                    if P.Id = KeyPass then
                        case Body of
                            'SetKey':
                                C.SetCurrentKey(Val);
                            'Desc':
                                C.Ascending(false);
                        end;
                    if (P.Id = BreakPass) and ((DoBreak) or (PassAt = 12)) then
                        currXMLport.Break();
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'Unused':
                ;
        end;
    end;
}

xmlport 63363 "REC FG1 R10 TabLF OU LN"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'Reset':
                C.Reset();
        end;
    end;
}

xmlport 63364 "REC FG1 R10 TabLF OU LV"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                SourceTableView = where(Val = filter(> 0));
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'Reset':
                C.Reset();
        end;
    end;
}

xmlport 63365 "REC FG1 R10 TabLF OU LB"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                SourceTableView = sorting(Val);
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'Reset':
                C.Reset();
        end;
    end;
}

xmlport 63366 "REC FG1 R10 TabLF OU LD"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                SourceTableView = order(descending);
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'Reset':
                C.Reset();
        end;
    end;
}

xmlport 63367 "REC FG1 R10 TabLF OO LD"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                SourceTableView = order(descending);
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10 Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10 Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10 Set";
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
        S: Codeunit "REC FG1 R10 Set";
    begin
        case Body of
            'Reset':
                C.Reset();
        end;
    end;
}

codeunit 63337 "REC FG1 R10 Element Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Break_Desc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_Desc_No_p1_b1_at0', RunTabNLOOP('Desc', 'No', 1, true, 0), 'par1/0 pre1(Id|Yes) par2/0 pre2(Id|Yes) row10 after20.1.0.4(|Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:}{p2:[10,2]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OO_db_Desc_No_p2_b1_at0', RunTabNLOOP('Desc', 'No', 2, true, 0), 'par1/0 pre1(Id|Yes) row10 after20.1.0.4(|Id|Yes) par2/20 pre2(Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_Desc_No_p1_b1_at0', RunTabNLOUP('Desc', 'No', 1, true, 0), 'par1/0 pre1(Id|Yes) par2/0 pre2(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:}{p2:[10,2][20,4][30,1][40,3]}{p3:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabNL_OU_db_Desc_No_p2_b1_at0', RunTabNLOUP('Desc', 'No', 2, true, 0), 'par1/0 pre1(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par2/40 pre2(Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}{p2:}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Break_NextPass_After_Desc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_Desc_No_p12_b0_at0', RunTabNLOOP('Desc', 'No', 12, false, 0), 'par1/0 pre1(Id|Yes) row40 after30.1.1.1(|Id|No) par2/30 pre2(Id|Yes) par3/30 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[40,3]}{p2:}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_Desc_No_p12_b0_at0', RunTabNLOUP('Desc', 'No', 12, false, 0), 'par1/0 pre1(Id|Yes) row40 row30 row20 row10 after10.1.1.2(|Id|No) par2/10 pre2(Id|Yes) par3/10 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3][30,1][20,4][10,2]}{p2:}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Break_NextPass_After_SetKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_SetKey_No_p12_b0_at0', RunTabNLOOP('SetKey', 'No', 12, false, 0), 'par1/0 pre1(Id|Yes) row30 after10.1.1.2(|Val|Yes) par2/10 pre2(Id|Yes) par3/10 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[30,1]}{p2:}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_SetKey_No_p12_b0_at0', RunTabNLOUP('SetKey', 'No', 12, false, 0), 'par1/0 pre1(Id|Yes) row30 row10 row40 row20 after20.1.0.4(|Val|Yes) par2/20 pre2(Id|Yes) par3/20 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][10,2][40,3][20,4]}{p2:}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Break_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_None_No_p1_b1_at0', RunTabNLOOP('None', 'No', 1, true, 0), 'par1/0 pre1(Id|Yes) par2/0 pre2(Id|Yes) row10 after20.1.0.4(|Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:}{p2:[10,2]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OO_db_None_No_p2_b1_at0', RunTabNLOOP('None', 'No', 2, true, 0), 'par1/0 pre1(Id|Yes) row10 after20.1.0.4(|Id|Yes) par2/20 pre2(Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_None_No_p1_b1_at0', RunTabNLOUP('None', 'No', 1, true, 0), 'par1/0 pre1(Id|Yes) par2/0 pre2(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:}{p2:[10,2][20,4][30,1][40,3]}{p3:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabNL_OU_db_None_No_p2_b1_at0', RunTabNLOUP('None', 'No', 2, true, 0), 'par1/0 pre1(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par2/40 pre2(Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}{p2:}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Break_SetKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_SetKey_No_p1_b1_at0', RunTabNLOOP('SetKey', 'No', 1, true, 0), 'par1/0 pre1(Id|Yes) par2/0 pre2(Id|Yes) row10 after20.1.0.4(|Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:}{p2:[10,2]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OO_db_SetKey_No_p2_b1_at0', RunTabNLOOP('SetKey', 'No', 2, true, 0), 'par1/0 pre1(Id|Yes) row10 after20.1.0.4(|Id|Yes) par2/20 pre2(Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_SetKey_No_p1_b1_at0', RunTabNLOUP('SetKey', 'No', 1, true, 0), 'par1/0 pre1(Id|Yes) par2/0 pre2(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:}{p2:[10,2][20,4][30,1][40,3]}{p3:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabNL_OU_db_SetKey_No_p2_b1_at0', RunTabNLOUP('SetKey', 'No', 2, true, 0), 'par1/0 pre1(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par2/40 pre2(Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}{p2:}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorPastFirstRow_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror RunTabNLOUI('Reset', 'No', 0, false, 1);
        Check(Observer, 'TabNL_OU_int_Reset_No_p0_b0_at1', GetLastErrorText(), 'Could not process node C. The following error occurred: LOOP par1/0 row1 row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 ');
        asserterror RunTabNLOUI('Reset', 'No', 0, false, 2);
        Check(Observer, 'TabNL_OU_int_Reset_No_p0_b0_at2', GetLastErrorText(), 'Could not process node C. The following error occurred: LOOP par1/0 row1 row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 ');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorPastFirstRow_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror RunTextOUI('Reset', 'No', 0, false, 1);
        Check(Observer, 'Text_OU_int_Reset_No_p0_b0_at1', GetLastErrorText(), 'Could not process node C. The following error occurred: LOOP row1 row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 ');
        asserterror RunTextOUI('Reset', 'No', 0, false, 2);
        Check(Observer, 'Text_OU_int_Reset_No_p0_b0_at2', GetLastErrorText(), 'Could not process node C. The following error occurred: LOOP row1 row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 ');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_AsgAhead_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_AsgAhead_No_p0_b0_at1', RunTabNLOUI('AsgAhead', 'No', 0, false, 1), 'par1/0 row1 row4 after4(|Number|Yes) post4 #{p1:[3][4]}');
        Check(Observer, 'TabNL_OU_int_AsgAhead_No_p0_b0_at2', RunTabNLOUI('AsgAhead', 'No', 0, false, 2), 'par1/0 row1 row2 row4 after4(|Number|Yes) post4 #{p1:[1][3][4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_AsgAhead_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_AsgAhead_No_p0_b0_at1', RunTextOOI('AsgAhead', 'No', 0, false, 1), 'row1 after4(|Number|Yes) post4 #[3]');
        Check(Observer, 'Text_OU_int_AsgAhead_No_p0_b0_at1', RunTextOUI('AsgAhead', 'No', 0, false, 1), 'row1 row4 after4(|Number|Yes) post4 #[3][4]');
        Check(Observer, 'Text_OU_int_AsgAhead_No_p0_b0_at2', RunTextOUI('AsgAhead', 'No', 0, false, 2), 'row1 row2 row4 after4(|Number|Yes) post4 #[1][3][4]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_AsgBehind_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_AsgBehind_No_p0_b0_at1', RunTabNLOUI('AsgBehind', 'No', 0, false, 1), 'par1/0 row1 row1 row2 row3 row4 after4(|Number|Yes) post4 #{p1:[0][1][2][3][4]}');
        Check(Observer, 'TabNL_OU_int_AsgBehind_No_p0_b0_at2', RunTabNLOUI('AsgBehind', 'No', 0, false, 2), 'par1/0 row1 row2 row1 row2 row3 row4 after4(|Number|Yes) post4 #{p1:[1][0][1][2][3][4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_AsgBehind_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_AsgBehind_No_p0_b0_at1', RunTextOOI('AsgBehind', 'No', 0, false, 1), 'row1 after1(|Number|Yes) post1 #[0]');
        Check(Observer, 'Text_OU_int_AsgBehind_No_p0_b0_at1', RunTextOUI('AsgBehind', 'No', 0, false, 1), 'row1 row1 row2 row3 row4 after4(|Number|Yes) post4 #[0][1][2][3][4]');
        Check(Observer, 'Text_OU_int_AsgBehind_No_p0_b0_at2', RunTextOUI('AsgBehind', 'No', 0, false, 2), 'row1 row2 row1 row2 row3 row4 after4(|Number|Yes) post4 #[1][0][1][2][3][4]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_AsgOut_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_AsgOut_No_p0_b0_at1', RunTabNLOUI('AsgOut', 'No', 0, false, 1), 'par1/0 row1 after10(|Number|Yes) post10 #{p1:[10]}');
        Check(Observer, 'TabNL_OU_int_AsgOut_No_p0_b0_at2', RunTabNLOUI('AsgOut', 'No', 0, false, 2), 'par1/0 row1 row2 after10(|Number|Yes) post10 #{p1:[1][10]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_AsgOut_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_AsgOut_No_p0_b0_at1', RunTextOOI('AsgOut', 'No', 0, false, 1), 'row1 after10(|Number|Yes) post10 #[10]');
        Check(Observer, 'Text_OU_int_AsgOut_No_p0_b0_at1', RunTextOUI('AsgOut', 'No', 0, false, 1), 'row1 after10(|Number|Yes) post10 #[10]');
        Check(Observer, 'Text_OU_int_AsgOut_No_p0_b0_at2', RunTextOUI('AsgOut', 'No', 0, false, 2), 'row1 row2 after10(|Number|Yes) post10 #[1][10]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_FiltCur_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_FiltCur_No_p0_b0_at1', RunTabNLOUI('FiltCur', 'No', 0, false, 1), 'par1/0 row1 after1(Number: 1|Number|Yes) post1 #{p1:[1]}');
        Check(Observer, 'TabNL_OU_int_FiltCur_No_p0_b0_at2', RunTabNLOUI('FiltCur', 'No', 0, false, 2), 'par1/0 row1 row2 after2(Number: 2|Number|Yes) post2 #{p1:[1][2]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_FiltCur_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_FiltCur_No_p0_b0_at1', RunTextOOI('FiltCur', 'No', 0, false, 1), 'row1 after1(Number: 1|Number|Yes) post1 #[1]');
        Check(Observer, 'Text_OU_int_FiltCur_No_p0_b0_at1', RunTextOUI('FiltCur', 'No', 0, false, 1), 'row1 after1(Number: 1|Number|Yes) post1 #[1]');
        Check(Observer, 'Text_OU_int_FiltCur_No_p0_b0_at2', RunTextOUI('FiltCur', 'No', 0, false, 2), 'row1 row2 after2(Number: 2|Number|Yes) post2 #[1][2]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_FilterWide_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_FilterWide_No_p0_b0_at1', RunTabNLOUI('FilterWide', 'No', 0, false, 1), 'par1/0 row1 row2 row3 row4 after4(Number: 1..6|Number|Yes) post4 #{p1:[1][2][3][4]}');
        Check(Observer, 'TabNL_OU_int_FilterWide_No_p0_b0_at2', RunTabNLOUI('FilterWide', 'No', 0, false, 2), 'par1/0 row1 row2 row3 row4 after4(Number: 1..6|Number|Yes) post4 #{p1:[1][2][3][4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_FilterWide_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_FilterWide_No_p0_b0_at1', RunTextOOI('FilterWide', 'No', 0, false, 1), 'row1 after2(Number: 1..6|Number|Yes) post2 #[1]');
        Check(Observer, 'Text_OU_int_FilterWide_No_p0_b0_at1', RunTextOUI('FilterWide', 'No', 0, false, 1), 'row1 row2 row3 row4 after4(Number: 1..6|Number|Yes) post4 #[1][2][3][4]');
        Check(Observer, 'Text_OU_int_FilterWide_No_p0_b0_at2', RunTextOUI('FilterWide', 'No', 0, false, 2), 'row1 row2 row3 row4 after4(Number: 1..6|Number|Yes) post4 #[1][2][3][4]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Filter_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_Filter_No_p0_b0_at1', RunTabNLOUI('Filter', 'No', 0, false, 1), 'par1/0 row1 row3 row4 after4(Number: 3..4|Number|Yes) post4 #{p1:[1][3][4]}');
        Check(Observer, 'TabNL_OU_int_Filter_No_p0_b0_at2', RunTabNLOUI('Filter', 'No', 0, false, 2), 'par1/0 row1 row2 row3 row4 after4(Number: 3..4|Number|Yes) post4 #{p1:[1][2][3][4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Filter_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_Filter_No_p0_b0_at1', RunTextOOI('Filter', 'No', 0, false, 1), 'row1 after3(Number: 3..4|Number|Yes) post3 #[1]');
        Check(Observer, 'Text_OU_int_Filter_No_p0_b0_at1', RunTextOUI('Filter', 'No', 0, false, 1), 'row1 row3 row4 after4(Number: 3..4|Number|Yes) post4 #[1][3][4]');
        Check(Observer, 'Text_OU_int_Filter_No_p0_b0_at2', RunTextOUI('Filter', 'No', 0, false, 2), 'row1 row2 row3 row4 after4(Number: 3..4|Number|Yes) post4 #[1][2][3][4]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_GetOut_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_GetOut_No_p0_b0_at1', RunTabNLOUI('GetOut', 'No', 0, false, 1), 'par1/0 row1 after7(|Number|Yes) post7 #{p1:[7]}');
        Check(Observer, 'TabNL_OU_int_GetOut_No_p0_b0_at2', RunTabNLOUI('GetOut', 'No', 0, false, 2), 'par1/0 row1 row2 after7(|Number|Yes) post7 #{p1:[1][7]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_GetOut_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_GetOut_No_p0_b0_at1', RunTextOOI('GetOut', 'No', 0, false, 1), 'row1 after7(|Number|Yes) post7 #[7]');
        Check(Observer, 'Text_OU_int_GetOut_No_p0_b0_at1', RunTextOUI('GetOut', 'No', 0, false, 1), 'row1 after7(|Number|Yes) post7 #[7]');
        Check(Observer, 'Text_OU_int_GetOut_No_p0_b0_at2', RunTextOUI('GetOut', 'No', 0, false, 2), 'row1 row2 after7(|Number|Yes) post7 #[1][7]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Get_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_Get_No_p0_b0_at1', RunTabNLOUI('Get', 'No', 0, false, 1), 'par1/0 row1 row4 after4(|Number|Yes) post4 #{p1:[3][4]}');
        Check(Observer, 'TabNL_OU_int_Get_No_p0_b0_at2', RunTabNLOUI('Get', 'No', 0, false, 2), 'par1/0 row1 row2 row4 after4(|Number|Yes) post4 #{p1:[1][3][4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Get_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_Get_No_p0_b0_at1', RunTextOOI('Get', 'No', 0, false, 1), 'row1 after4(|Number|Yes) post4 #[3]');
        Check(Observer, 'Text_OU_int_Get_No_p0_b0_at1', RunTextOUI('Get', 'No', 0, false, 1), 'row1 row4 after4(|Number|Yes) post4 #[3][4]');
        Check(Observer, 'Text_OU_int_Get_No_p0_b0_at2', RunTextOUI('Get', 'No', 0, false, 2), 'row1 row2 row4 after4(|Number|Yes) post4 #[1][3][4]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Next_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_int_Next_No_p0_b0_at1', RunTabNLOUI('Next', 'No', 0, false, 1), 'par1/0 row1 row3 row4 after4(|Number|Yes) post4 #{p1:[2][3][4]}');
        Check(Observer, 'TabNL_OU_int_Next_No_p0_b0_at2', RunTabNLOUI('Next', 'No', 0, false, 2), 'par1/0 row1 row2 row4 after4(|Number|Yes) post4 #{p1:[1][3][4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Next_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_Next_No_p0_b0_at1', RunTextOOI('Next', 'No', 0, false, 1), 'row1 after3(|Number|Yes) post3 #[2]');
        Check(Observer, 'Text_OU_int_Next_No_p0_b0_at1', RunTextOUI('Next', 'No', 0, false, 1), 'row1 row3 row4 after4(|Number|Yes) post4 #[2][3][4]');
        Check(Observer, 'Text_OU_int_Next_No_p0_b0_at2', RunTextOUI('Next', 'No', 0, false, 2), 'row1 row2 row4 after4(|Number|Yes) post4 #[1][3][4]');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Reset_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_int_Reset_No_p0_b0_at1', RunTextOOI('Reset', 'No', 0, false, 1), 'row1 after2(|Number|Yes) post2 #[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_ByVal_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_ByVal_None_First_p0_b0_at1', RunTabLFOULB('None', 'First', 0, false, 1), 'par1/0 row30 row40 row20 after20.1.1.4(|Val|Yes) post20.1.1.4 #{p1:[30,1][40,3][20,4]}');
        Check(Observer, 'TabLF_OU_ByVal_None_Back_p0_b0_at1', RunTabLFOULB('None', 'Back', 0, false, 1), 'par1/0 row30 row10 row40 row20 after20.1.1.4(|Val|Yes) post20.1.1.4 #{p1:[30,1][10,2][40,3][20,4]}');
        Check(Observer, 'TabLF_OU_ByVal_None_Own_p0_b0_at1', RunTabLFOULB('None', 'Own', 0, false, 1), 'par1/0 row30 row40 row20 after20.1.1.4(|Val|Yes) post20.1.1.4 #{p1:[30,1][40,3][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_ByVal_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_ByVal_Reset_First_p0_b0_at1', RunTabLFOULB('Reset', 'First', 0, false, 1), 'par1/0 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][40,3]}');
        Check(Observer, 'TabLF_OU_ByVal_Reset_Back_p0_b0_at1', RunTabLFOULB('Reset', 'Back', 0, false, 1), 'par1/0 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][40,3]}');
        Check(Observer, 'TabLF_OU_ByVal_Reset_Own_p0_b0_at1', RunTabLFOULB('Reset', 'Own', 0, false, 1), 'par1/0 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_DescV_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_DescV_None_First_p0_b0_at1', RunTabLFOULD('None', 'First', 0, false, 1), 'par1/0 row40 row20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[40,3][20,4][10,2]}');
        Check(Observer, 'TabLF_OU_DescV_None_Back_p0_b0_at1', RunTabLFOULD('None', 'Back', 0, false, 1), 'par1/0 row40 row30 row20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[40,3][30,1][20,4][10,2]}');
        Check(Observer, 'TabLF_OU_DescV_None_Own_p0_b0_at1', RunTabLFOULD('None', 'Own', 0, false, 1), 'par1/0 row40 row20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[40,3][20,4][10,2]}');
        Check(Observer, 'TabLF_OO_DescV_None_First_p0_b0_at1', RunTabLFOOLD('None', 'First', 0, false, 1), 'par1/0 row40 after20.1.1.4(|Id|No) post20.1.1.4 #{p1:[40,3]}');
        Check(Observer, 'TabLF_OO_DescV_None_Back_p0_b0_at1', RunTabLFOOLD('None', 'Back', 0, false, 1), 'par1/0 row40 after30.1.0.1(|Id|No) post30.1.0.1 #{p1:[40,3]}');
        Check(Observer, 'TabLF_OO_DescV_None_Own_p0_b0_at1', RunTabLFOOLD('None', 'Own', 0, false, 1), 'par1/0 row40 after20.1.1.4(|Id|No) post20.1.1.4 #{p1:[40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_DescV_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_DescV_Reset_First_p0_b0_at1', RunTabLFOULD('Reset', 'First', 0, false, 1), 'par1/0 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3]}');
        Check(Observer, 'TabLF_OU_DescV_Reset_Back_p0_b0_at1', RunTabLFOULD('Reset', 'Back', 0, false, 1), 'par1/0 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3]}');
        Check(Observer, 'TabLF_OU_DescV_Reset_Own_p0_b0_at1', RunTabLFOULD('Reset', 'Own', 0, false, 1), 'par1/0 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3]}');
        Check(Observer, 'TabLF_OO_DescV_Reset_First_p0_b0_at1', RunTabLFOOLD('Reset', 'First', 0, false, 1), 'par1/0 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3]}');
        Check(Observer, 'TabLF_OO_DescV_Reset_Back_p0_b0_at1', RunTabLFOOLD('Reset', 'Back', 0, false, 1), 'par1/0 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3]}');
        Check(Observer, 'TabLF_OO_DescV_Reset_Own_p0_b0_at1', RunTabLFOOLD('Reset', 'Own', 0, false, 1), 'par1/0 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_NoView_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_NoView_None_First_p0_b0_at1', RunTabLFOULN('None', 'First', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_NoView_None_Back_p0_b0_at1', RunTabLFOULN('None', 'Back', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_NoView_None_Own_p0_b0_at1', RunTabLFOULN('None', 'Own', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_NoView_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_NoView_Reset_First_p0_b0_at1', RunTabLFOULN('Reset', 'First', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_NoView_Reset_Back_p0_b0_at1', RunTabLFOULN('Reset', 'Back', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_NoView_Reset_Own_p0_b0_at1', RunTabLFOULN('Reset', 'Own', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_ValPos_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_ValPos_None_First_p0_b0_at1', RunTabLFOULV('None', 'First', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_ValPos_None_Back_p0_b0_at1', RunTabLFOULV('None', 'Back', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_ValPos_None_Own_p0_b0_at1', RunTabLFOULV('None', 'Own', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_ValPos_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OU_ValPos_Reset_First_p0_b0_at1', RunTabLFOULV('Reset', 'First', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_ValPos_Reset_Back_p0_b0_at1', RunTabLFOULV('Reset', 'Back', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabLF_OU_ValPos_Reset_Own_p0_b0_at1', RunTabLFOULV('Reset', 'Own', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Marks_MarkAhead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_db_MarkAhead_No_p0_b0_at1', RunTabNLOUM('MarkAhead', 'No', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(Marked: Yes|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Check(Observer, 'TabNL_OU_db_MarkAhead_No_p0_b0_at2', RunTabNLOUM('MarkAhead', 'No', 0, false, 2), 'par1/0 row10 row20 row30 row40 after40.1.1.3(Marked: Yes|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Marks_MarkStay()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_db_MarkStay_No_p0_b0_at1', RunTabNLOUM('MarkStay', 'No', 0, false, 1), 'par1/0 row10 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #{p1:[30,1]}');
        Check(Observer, 'TabNL_OU_db_MarkStay_No_p0_b0_at2', RunTabNLOUM('MarkStay', 'No', 0, false, 2), 'par1/0 row10 row20 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure Marks_MarkTwo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_db_MarkTwo_No_p0_b0_at1', RunTextOOM('MarkTwo', 'No', 0, false, 1), 'row10 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_OU_db_MarkTwo_No_p0_b0_at1', RunTextOUM('MarkTwo', 'No', 0, false, 1), 'row10 row30 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Check(Observer, 'TabNL_OO_db_MarkTwo_No_p0_b0_at1', RunTabNLOOM('MarkTwo', 'No', 0, false, 1), 'par1/0 row10 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_db_MarkTwo_No_p0_b0_at1', RunTabNLOUM('MarkTwo', 'No', 0, false, 1), 'par1/0 row10 row30 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2][30,1]}');
        Check(Observer, 'TabNL_OU_db_MarkTwo_No_p0_b0_at2', RunTabNLOUM('MarkTwo', 'No', 0, false, 2), 'par1/0 row10 row20 row30 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #{p1:[10,2][20,4][30,1]}');
        Observer.Verify();
    end;

    [Test]
    procedure NoBreak_Desc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_Desc_No_p1_b0_at0', RunTabNLOOP('Desc', 'No', 1, false, 0), 'par1/0 pre1(Id|Yes) row40 after30.1.1.1(|Id|No) par2/30 pre2(Id|Yes) row10 after20.1.0.4(|Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[40,3]}{p2:[10,2]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OO_db_Desc_No_p2_b0_at0', RunTabNLOOP('Desc', 'No', 2, false, 0), 'par1/0 pre1(Id|Yes) row10 after20.1.0.4(|Id|Yes) par2/20 pre2(Id|Yes) row40 after30.1.1.1(|Id|No) par3/30 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[40,3]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_Desc_No_p1_b0_at0', RunTabNLOUP('Desc', 'No', 1, false, 0), 'par1/0 pre1(Id|Yes) row40 row30 row20 row10 after10.1.1.2(|Id|No) par2/10 pre2(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[40,3][30,1][20,4][10,2]}{p2:[10,2][20,4][30,1][40,3]}{p3:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabNL_OU_db_Desc_No_p2_b0_at0', RunTabNLOUP('Desc', 'No', 2, false, 0), 'par1/0 pre1(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par2/40 pre2(Id|Yes) row40 row30 row20 row10 after10.1.1.2(|Id|No) par3/10 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}{p2:[40,3][30,1][20,4][10,2]}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure NoBreak_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_None_No_p1_b0_at0', RunTabNLOOP('None', 'No', 1, false, 0), 'par1/0 pre1(Id|Yes) row10 after20.1.0.4(|Id|Yes) par2/20 pre2(Id|Yes) row10 after20.1.0.4(|Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[10,2]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_None_No_p1_b0_at0', RunTabNLOUP('None', 'No', 1, false, 0), 'par1/0 pre1(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par2/40 pre2(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}{p2:[10,2][20,4][30,1][40,3]}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure NoBreak_SetKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_db_SetKey_No_p1_b0_at0', RunTabNLOOP('SetKey', 'No', 1, false, 0), 'par1/0 pre1(Id|Yes) row30 after10.1.1.2(|Val|Yes) par2/10 pre2(Id|Yes) row10 after20.1.0.4(|Id|Yes) par3/20 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[30,1]}{p2:[10,2]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OO_db_SetKey_No_p2_b0_at0', RunTabNLOOP('SetKey', 'No', 2, false, 0), 'par1/0 pre1(Id|Yes) row10 after20.1.0.4(|Id|Yes) par2/20 pre2(Id|Yes) row30 after10.1.1.2(|Val|Yes) par3/10 pre3(Id|Yes) row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}{p2:[30,1]}{p3:[10,2]}');
        Check(Observer, 'TabNL_OU_db_SetKey_No_p1_b0_at0', RunTabNLOUP('SetKey', 'No', 1, false, 0), 'par1/0 pre1(Id|Yes) row30 row10 row40 row20 after20.1.0.4(|Val|Yes) par2/20 pre2(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par3/40 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][10,2][40,3][20,4]}{p2:[10,2][20,4][30,1][40,3]}{p3:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabNL_OU_db_SetKey_No_p2_b0_at0', RunTabNLOUP('SetKey', 'No', 2, false, 0), 'par1/0 pre1(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) par2/40 pre2(Id|Yes) row30 row10 row40 row20 after20.1.0.4(|Val|Yes) par3/20 pre3(Id|Yes) row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}{p2:[30,1][10,2][40,3][20,4]}{p3:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure TemporarySetElsewhere_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Filter_First_p0_b0_at1', RunTextOOTP('Filter', 'First', 0, false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'TabNL_OU_Pre_Filter_First_p0_b0_at1', RunTabNLOUTP('Filter', 'First', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(Id: 25..99|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure TemporarySetElsewhere_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Get_First_p0_b0_at1', RunTextOOTP('Get', 'First', 0, false, 1), 'row10 after40.1.1.3(|Id|Yes) post40.1.1.3 #[30,1]');
        Check(Observer, 'TabNL_OU_Pre_Get_First_p0_b0_at1', RunTabNLOUTP('Get', 'First', 0, false, 1), 'par1/0 row10 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure TemporarySetElsewhere_Next()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Next_First_p0_b0_at1', RunTextOOTP('Next', 'First', 0, false, 1), 'row10 after40.1.1.3(|Id|Yes) post40.1.1.3 #[30,1]');
        Check(Observer, 'TabNL_OU_Pre_Next_First_p0_b0_at1', RunTabNLOUTP('Next', 'First', 0, false, 1), 'par1/0 row10 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_DelNext_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_DelNext_No_p0_b0_at1', RunTabNLOOTB('DelNext', 'No', 0, false, 1), 'par1/40 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_DelNext_No_p0_b0_at1', RunTabNLOUTP('DelNext', 'No', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_DelNext_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_DelNext_No_p0_b0_at1', RunTextOOTP('DelNext', 'No', 0, false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_OU_Before_DelNext_No_p0_b0_at1', RunTextOUTB('DelNext', 'No', 0, false, 1), 'row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_DelNext_No_p0_b0_at2', RunTextOUTB('DelNext', 'No', 0, false, 2), 'row10 row20 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Desc_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_Desc_No_p0_b0_at1', RunTabNLOOTB('Desc', 'No', 0, false, 1), 'par1/40 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_Desc_No_p0_b0_at1', RunTabNLOUTP('Desc', 'No', 0, false, 1), 'par1/0 row10 after10.1.1.2(|Id|No) post10.1.1.2 #{p1:[10,2]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Desc_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Desc_No_p0_b0_at1', RunTextOOTP('Desc', 'No', 0, false, 1), 'row10 after10.1.1.2(|Id|No) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OU_Before_Desc_No_p0_b0_at1', RunTextOUTB('Desc', 'No', 0, false, 1), 'row10 after10.1.1.2(|Id|No) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OU_Before_Desc_No_p0_b0_at2', RunTextOUTB('Desc', 'No', 0, false, 2), 'row10 row20 row10 after10.1.1.2(|Id|No) post10.1.1.2 #[10,2][20,4][10,2]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Filter_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_Filter_No_p0_b0_at1', RunTabNLOOTB('Filter', 'No', 0, false, 1), 'par1/40 row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_Filter_No_p0_b0_at1', RunTabNLOUTP('Filter', 'No', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(Id: 25..99|Id|Yes) post40.1.1.3 #{p1:[10,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Filter_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Filter_No_p0_b0_at1', RunTextOOTP('Filter', 'No', 0, false, 1), 'row10 after30.1.1.1(Id: 25..99|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_OU_Before_Filter_No_p0_b0_at1', RunTextOUTB('Filter', 'No', 0, false, 1), 'row10 row30 row40 after40.1.1.3(Id: 25..99|Id|Yes) post40.1.1.3 #[10,2][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_Filter_No_p0_b0_at2', RunTextOUTB('Filter', 'No', 0, false, 2), 'row10 row20 row30 row40 after40.1.1.3(Id: 25..99|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_FldAsg_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_FldAsg_No_p0_b0_at1', RunTabNLOOTB('FldAsg', 'No', 0, false, 1), 'par1/40 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,7]}');
        Check(Observer, 'TabNL_OU_Pre_FldAsg_No_p0_b0_at1', RunTabNLOUTP('FldAsg', 'No', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,7][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_FldAsg_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_FldAsg_No_p0_b0_at1', RunTextOOTP('FldAsg', 'No', 0, false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,7]');
        Check(Observer, 'Text_OU_Before_FldAsg_No_p0_b0_at1', RunTextOUTB('FldAsg', 'No', 0, false, 1), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,7][20,4][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_FldAsg_No_p0_b0_at2', RunTextOUTB('FldAsg', 'No', 0, false, 2), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,7][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Get_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_Get_No_p0_b0_at1', RunTabNLOOTB('Get', 'No', 0, false, 1), 'par1/40 row10 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1]}');
        Check(Observer, 'TabNL_OU_Pre_Get_No_p0_b0_at1', RunTabNLOUTP('Get', 'No', 0, false, 1), 'par1/0 row10 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Get_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Get_No_p0_b0_at1', RunTextOOTP('Get', 'No', 0, false, 1), 'row10 after40.1.1.3(|Id|Yes) post40.1.1.3 #[30,1]');
        Check(Observer, 'Text_OU_Before_Get_No_p0_b0_at1', RunTextOUTB('Get', 'No', 0, false, 1), 'row10 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[30,1][40,3]');
        Check(Observer, 'Text_OU_Before_Get_No_p0_b0_at2', RunTextOUTB('Get', 'No', 0, false, 2), 'row10 row20 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_InsAhead_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_InsAhead_No_p0_b0_at1', RunTabNLOOTB('InsAhead', 'No', 0, false, 1), 'par1/40 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_InsAhead_No_p0_b0_at1', RunTabNLOUTP('InsAhead', 'No', 0, false, 1), 'par1/0 row10 row20 row25 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][25,9][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_InsAhead_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_InsAhead_No_p0_b0_at1', RunTextOOTP('InsAhead', 'No', 0, false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OU_Before_InsAhead_No_p0_b0_at1', RunTextOUTB('InsAhead', 'No', 0, false, 1), 'row10 row20 row25 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][25,9][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_InsAhead_No_p0_b0_at2', RunTextOUTB('InsAhead', 'No', 0, false, 2), 'row10 row20 row25 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][25,9][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_InsBehind_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_InsBehind_No_p0_b0_at1', RunTabNLOOTB('InsBehind', 'No', 0, false, 1), 'par1/40 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_InsBehind_No_p0_b0_at1', RunTabNLOUTP('InsBehind', 'No', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_InsBehind_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_InsBehind_No_p0_b0_at1', RunTextOOTP('InsBehind', 'No', 0, false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OU_Before_InsBehind_No_p0_b0_at1', RunTextOUTB('InsBehind', 'No', 0, false, 1), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_InsBehind_No_p0_b0_at2', RunTextOUTB('InsBehind', 'No', 0, false, 2), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_InsOwn_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_InsOwn_No_p0_b0_at1', RunTabNLOOTB('InsOwn', 'No', 0, false, 1), 'par1/40 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,9]}');
        Check(Observer, 'TabNL_OU_Pre_InsOwn_No_p0_b0_at1', RunTabNLOUTP('InsOwn', 'No', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[25,9][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_InsOwn_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_InsOwn_No_p0_b0_at1', RunTextOOTP('InsOwn', 'No', 0, false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[25,9]');
        Check(Observer, 'Text_OU_Before_InsOwn_No_p0_b0_at1', RunTextOUTB('InsOwn', 'No', 0, false, 1), 'row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[25,9][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_InsOwn_No_p0_b0_at2', RunTextOUTB('InsOwn', 'No', 0, false, 2), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][25,9][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_KeyAsg_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_KeyAsg_No_p0_b0_at1', RunTabNLOOTB('KeyAsg', 'No', 0, false, 1), 'par1/40 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[25,2]}');
        Check(Observer, 'TabNL_OU_Pre_KeyAsg_No_p0_b0_at1', RunTabNLOUTP('KeyAsg', 'No', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[25,2][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_KeyAsg_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_KeyAsg_No_p0_b0_at1', RunTextOOTP('KeyAsg', 'No', 0, false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[25,2]');
        Check(Observer, 'Text_OU_Before_KeyAsg_No_p0_b0_at1', RunTextOUTB('KeyAsg', 'No', 0, false, 1), 'row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[25,2][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_KeyAsg_No_p0_b0_at2', RunTextOUTB('KeyAsg', 'No', 0, false, 2), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][25,4][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_ModNext_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_ModNext_No_p0_b0_at1', RunTabNLOOTB('ModNext', 'No', 0, false, 1), 'par1/40 row10 after20.1.0.8(|Id|Yes) post20.1.0.8 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_ModNext_No_p0_b0_at1', RunTabNLOUTP('ModNext', 'No', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,8][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_ModNext_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_ModNext_No_p0_b0_at1', RunTextOOTP('ModNext', 'No', 0, false, 1), 'row10 after20.1.0.8(|Id|Yes) post20.1.0.8 #[10,2]');
        Check(Observer, 'Text_OU_Before_ModNext_No_p0_b0_at1', RunTextOUTB('ModNext', 'No', 0, false, 1), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,8][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_ModNext_No_p0_b0_at2', RunTextOUTB('ModNext', 'No', 0, false, 2), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][30,8][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Next_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_Next_No_p0_b0_at1', RunTabNLOOTB('Next', 'No', 0, false, 1), 'par1/40 row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #{p1:[20,4]}');
        Check(Observer, 'TabNL_OU_Pre_Next_No_p0_b0_at1', RunTabNLOUTP('Next', 'No', 0, false, 1), 'par1/0 row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Next_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Next_No_p0_b0_at1', RunTextOOTP('Next', 'No', 0, false, 1), 'row10 after30.1.1.1(|Id|Yes) post30.1.1.1 #[20,4]');
        Check(Observer, 'Text_OU_Before_Next_No_p0_b0_at1', RunTextOUTB('Next', 'No', 0, false, 1), 'row10 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[20,4][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_Next_No_p0_b0_at2', RunTextOUTB('Next', 'No', 0, false, 2), 'row10 row20 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Reset_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_Reset_No_p0_b0_at1', RunTabNLOOTB('Reset', 'No', 0, false, 1), 'par1/40 row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_Reset_No_p0_b0_at1', RunTabNLOUTP('Reset', 'No', 0, false, 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Reset_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_Reset_No_p0_b0_at1', RunTextOOTP('Reset', 'No', 0, false, 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OU_Before_Reset_No_p0_b0_at1', RunTextOUTB('Reset', 'No', 0, false, 1), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Check(Observer, 'Text_OU_Before_Reset_No_p0_b0_at2', RunTextOUTB('Reset', 'No', 0, false, 2), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SetKey_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_Before_SetKey_No_p0_b0_at1', RunTabNLOOTB('SetKey', 'No', 0, false, 1), 'par1/40 row10 after40.1.1.3(|Val|Yes) post40.1.1.3 #{p1:[10,2]}');
        Check(Observer, 'TabNL_OU_Pre_SetKey_No_p0_b0_at1', RunTabNLOUTP('SetKey', 'No', 0, false, 1), 'par1/0 row10 row40 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #{p1:[10,2][40,3][20,4]}');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SetKey_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_Pre_SetKey_No_p0_b0_at1', RunTextOOTP('SetKey', 'No', 0, false, 1), 'row10 after40.1.1.3(|Val|Yes) post40.1.1.3 #[10,2]');
        Check(Observer, 'Text_OU_Before_SetKey_No_p0_b0_at1', RunTextOUTB('SetKey', 'No', 0, false, 1), 'row10 row40 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2][40,3][20,4]');
        Check(Observer, 'Text_OU_Before_SetKey_No_p0_b0_at2', RunTextOUTB('SetKey', 'No', 0, false, 2), 'row10 row20 after20.1.0.4(|Val|Yes) post20.1.0.4 #[10,2][20,4]');
        Observer.Verify();
    end;

    local procedure RunTextOOM(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 Text OO M";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOUM(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 Text OU M";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOOM(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabNL OO M";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOUM(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabNL OU M";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOOTP(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 Text OO TP";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOUTB(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 Text OU TB";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.Fill();
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOOTB(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabNL OO TB";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.Fill();
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOUTP(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabNL OU TP";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOOI(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 Text OO I";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOUI(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 Text OU I";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOUI(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabNL OU I";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOOP(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabNL OO P";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(3, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOUP(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabNL OU P";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(3, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOULN(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabLF OU LN";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOULV(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabLF OU LV";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOULB(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabLF OU LB";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 1);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOULD(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabLF OU LD";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 3);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOOLD(Body: Text; Change: Text; PassAt: Integer; Break: Boolean; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10 Set";
        V: XmlPort "REC FG1 R10 TabLF OO LD";
        Blob: Record "REC FG1 R10 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 3);
        S.Start(Change);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, Change, PassAt, Break, AtCall);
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
