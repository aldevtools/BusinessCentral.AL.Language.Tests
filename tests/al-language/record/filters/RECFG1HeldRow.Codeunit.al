// Area: the row the record of an XmlPort table element holds after AL code changed the group 1 filter of its table while a
//   row was exported (OnAfterGetRecord of the element). Measured rules:
//   1. After OnAfterGetRecord (also after currXMLport.Skip()) the element reads its next row from the current key position,
//      under the filters as they stand then, within its link. MaxOccurs = Unbounded exports it; MaxOccurs = Once reads it
//      too and the record holds it; with no next row the record keeps the current row.
//   2. A parent row whose element finds no row leaves the record as it is. An Xml export with MinOccurs = Once writes one
//      element from that record; MinOccurs = Zero and a VariableText export write none.
// Test names: the group. Cell names: element (Top: the table element is the root; Text: below a text element; TabNL: below a
//   table element, no LinkTable; TabLF: LinkTable and LinkFields; TabL: LinkTable without LinkFields) _ MinOccurs and
//   MaxOccurs (Z, O = Zero, Once; O, U = Once, Unbounded) _ format (X: Xml, V: VariableText) _ n child rows 1..n (Flag is
//   false in row 2; per parent row for TabLF) _ p parent rows (1; 2E: two, the second without child rows, which TabNL and
//   TabL get from a filter the parent trigger sets; 2R: two, both with rows) _ change in the first OnAfterGetRecord (None;
//   Keep: a set is held, no change; First: another variable makes the first set, Flag = true; Repl: another variable
//   replaces a held set; Back: the holding variable takes Flag = true back; Own, OwnR: the element's own record sets it,
//   without and with a held set; a trailing S: and Skip) _ R (the triggers read the record) or D (document only).
// The value: "row" + id per OnAfterGetRecord, "par" + parent id / held id in the parent trigger, "post" + held id in
//   OnPostXmlPort, "#", the lines of the document.
// BC versions: 28.5 (two equal runs of the full 1576-cell matrix with a standalone app); these 153 cells pass in this form on 27.5,
//   28.5 and 29.0 (standalone app)

table 63308 "REC FG1 R8 Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
        field(3; Flag; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 63310 "REC FG1 R8 Par"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 63311 "REC FG1 R8 Blob"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63326 "REC FG1 R8 Set"
{
    SingleInstance = true;

    var
        A: Record "REC FG1 R8 Row";
        B: Record "REC FG1 R8 Row";
        Dirty: Boolean;
        Calls: Integer;
        Seen: Text;

    procedure Reset(Rows: Integer; Parents: Text)
    var
        R: Record "REC FG1 R8 Row";
        P: Record "REC FG1 R8 Par";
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
        for I := 1 to Rows do begin
            Row(I, 1, I <> 2);
            if Parents = '2R' then
                Row(10 + I, 2, I <> 2);
        end;
        P.Id := 1;
        P.Insert();
        if Parents <> '1' then begin
            P.Id := 2;
            P.Insert();
        end;
        Calls := 0;
        Seen := '';
    end;

    local procedure Row(Id: Integer; ParentId: Integer; Flag: Boolean)
    var
        R: Record "REC FG1 R8 Row";
    begin
        R.Id := Id;
        R.ParentId := ParentId;
        R.Flag := Flag;
        R.Insert();
    end;

    procedure Start(Which: Text)
    begin
        case Which of
            'all':
                begin
                    A.FilterGroup(1);
                    A.SetRange(Id, 0, 1000);
                    A.FilterGroup(0);
                    Dirty := true;
                end;
            'flag':
                begin
                    A.FilterGroup(1);
                    A.SetRange(Flag, true);
                    A.FilterGroup(0);
                    Dirty := true;
                end;
        end;
    end;

    // a second variable replaces the set, or makes the first one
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

    // a parent row without child rows, for an element that reads the same rows below every parent row
    procedure EmptySet()
    begin
        B.FilterGroup(1);
        B.SetRange(Id, 100);
        B.FilterGroup(0);
        Dirty := true;
    end;

    procedure MarkDirty()
    begin
        Dirty := true;
    end;

    procedure First(): Boolean
    begin
        Calls += 1;
        exit(Calls = 1);
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Document(var Blob: Record "REC FG1 R8 Blob" temporary): Text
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
                Doc += Line + ';';
        end;
        exit(Doc);
    end;
}

xmlport 63308 "REC FG1 R8 Top OO V"
{
    Direction = Export;
    UseRequestPage = false;
    Format = VariableText;
    schema
    {
        tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63309 "REC FG1 R8 Top OO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63310 "REC FG1 R8 Top ZO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63311 "REC FG1 R8 Top ZU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63312 "REC FG1 R8 Text OO V"
{
    Direction = Export;
    UseRequestPage = false;
    Format = VariableText;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63313 "REC FG1 R8 Text OO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63314 "REC FG1 R8 Text ZO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63315 "REC FG1 R8 Text ZU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63316 "REC FG1 R8 TabNL OO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63317 "REC FG1 R8 TabNL OU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63318 "REC FG1 R8 TabNL ZO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63319 "REC FG1 R8 TabNL ZU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63320 "REC FG1 R8 TabLF OO V"
{
    Direction = Export;
    UseRequestPage = false;
    Format = VariableText;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63334 "REC FG1 R8 TabLF OO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63335 "REC FG1 R8 TabLF OU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63336 "REC FG1 R8 TabLF ZO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63337 "REC FG1 R8 TabLF ZU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                LinkTable = P;
                LinkFields = ParentId = field(Id);
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63338 "REC FG1 R8 TabL OO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                LinkTable = P;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63339 "REC FG1 R8 TabL OU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = P;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63340 "REC FG1 R8 TabL ZO X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                LinkTable = P;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

xmlport 63341 "REC FG1 R8 TabL ZU X"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R8 Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R8 Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Unbounded;
                LinkTable = P;
                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.First() then begin
                        case Action of
                            'other':
                                S.OtherSets();
                            'back':
                                S.HolderTakesBack();
                            'own':
                                begin
                                    C.FilterGroup(1);
                                    C.SetRange(Flag, true);
                                    C.FilterGroup(0);
                                    S.MarkDirty();
                                end;
                        end;
                        if DoSkip then
                            currXMLport.Skip();
                    end;
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R8 Set";
                begin
                    if DocOnly then
                        S.Add('par' + Format(P.Id))
                    else
                        S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                    if EmptySecond and (P.Id = 2) then
                        S.EmptySet();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R8 Set";
    begin
        if not DocOnly then
            S.Add('post' + Format(C.Id));
    end;

    var
        Action: Text;
        DoSkip: Boolean;
        DocOnly: Boolean;
        EmptySecond: Boolean;

    procedure Setup(NewAction: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean)
    begin
        Action := NewAction;
        DoSkip := Skip;
        DocOnly := OnlyDoc;
        EmptySecond := Empty2;
    end;
}

codeunit 63327 "REC FG1 R8 Held Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Held_Top()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Top_OO_X_n2_p1_None_R', RunTopOOX(2, '1', 'none', 'no', false, false, false), 'row1 post2 #<C>;<I>1</I>;</C>;');
        Check(Observer, 'Top_OO_X_n2_p1_First_R', RunTopOOX(2, '1', 'none', 'other', false, false, false), 'row1 post1 #<C>;<I>1</I>;</C>;');
        Check(Observer, 'Top_OO_X_n2_p1_Repl_R', RunTopOOX(2, '1', 'all', 'other', false, false, false), 'row1 post1 #<C>;<I>1</I>;</C>;');
        Check(Observer, 'Top_OO_X_n2_p1_Back_R', RunTopOOX(2, '1', 'flag', 'back', false, false, false), 'row1 post2 #<C>;<I>1</I>;</C>;');
        Check(Observer, 'Top_OO_X_n2_p1_BackS_R', RunTopOOX(2, '1', 'flag', 'back', true, false, false), 'row1 post2 #');
        Check(Observer, 'Top_ZU_X_n2_p1_None_R', RunTopZUX(2, '1', 'none', 'no', false, false, false), 'row1 row2 post2 #<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;');
        Check(Observer, 'Top_ZU_X_n2_p1_First_R', RunTopZUX(2, '1', 'none', 'other', false, false, false), 'row1 post1 #<C>;<I>1</I>;</C>;');
        Check(Observer, 'Top_ZU_X_n2_p1_Repl_R', RunTopZUX(2, '1', 'all', 'other', false, false, false), 'row1 post1 #<C>;<I>1</I>;</C>;');
        Check(Observer, 'Top_ZU_X_n2_p1_Back_R', RunTopZUX(2, '1', 'flag', 'back', false, false, false), 'row1 row2 post2 #<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;');
        Check(Observer, 'Top_ZU_X_n2_p1_BackS_R', RunTopZUX(2, '1', 'flag', 'back', true, false, false), 'row1 row2 post2 #<C>;<I>2</I>;</C>;');
        Observer.Verify();
    end;

    [Test]
    procedure Held_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_X_n2_p1_None_R', RunTextOOX(2, '1', 'none', 'no', false, false, false), 'row1 post2 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_OO_X_n2_p1_First_R', RunTextOOX(2, '1', 'none', 'other', false, false, false), 'row1 post1 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_OO_X_n2_p1_Repl_R', RunTextOOX(2, '1', 'all', 'other', false, false, false), 'row1 post1 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_OO_X_n2_p1_Back_R', RunTextOOX(2, '1', 'flag', 'back', false, false, false), 'row1 post2 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_OO_X_n2_p1_BackS_R', RunTextOOX(2, '1', 'flag', 'back', true, false, false), 'row1 post2 #<R />;');
        Check(Observer, 'Text_ZU_X_n2_p1_None_R', RunTextZUX(2, '1', 'none', 'no', false, false, false), 'row1 row2 post2 #<R>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</R>;');
        Check(Observer, 'Text_ZU_X_n2_p1_First_R', RunTextZUX(2, '1', 'none', 'other', false, false, false), 'row1 post1 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_ZU_X_n2_p1_Repl_R', RunTextZUX(2, '1', 'all', 'other', false, false, false), 'row1 post1 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_ZU_X_n2_p1_Back_R', RunTextZUX(2, '1', 'flag', 'back', false, false, false), 'row1 row2 post2 #<R>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</R>;');
        Check(Observer, 'Text_ZU_X_n2_p1_BackS_R', RunTextZUX(2, '1', 'flag', 'back', true, false, false), 'row1 row2 post2 #<R>;<C>;<I>2</I>;</C>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure Held_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_X_n2_p1_None_R', RunTabNLOOX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p1_First_R', RunTabNLOOX(2, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p1_Repl_R', RunTabNLOOX(2, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p1_Back_R', RunTabNLOOX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p1_BackS_R', RunTabNLOOX(2, '1', 'flag', 'back', true, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabNL_ZU_X_n2_p1_None_R', RunTabNLZUX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_ZU_X_n2_p1_First_R', RunTabNLZUX(2, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_ZU_X_n2_p1_Repl_R', RunTabNLZUX(2, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_ZU_X_n2_p1_Back_R', RunTabNLZUX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_ZU_X_n2_p1_BackS_R', RunTabNLZUX(2, '1', 'flag', 'back', true, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure Held_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_X_n2_p1_None_R', RunTabLFOOX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_First_R', RunTabLFOOX(2, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_Repl_R', RunTabLFOOX(2, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_Back_R', RunTabLFOOX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_BackS_R', RunTabLFOOX(2, '1', 'flag', 'back', true, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n2_p1_None_R', RunTabLFZUX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n2_p1_First_R', RunTabLFZUX(2, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n2_p1_Repl_R', RunTabLFZUX(2, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n2_p1_Back_R', RunTabLFZUX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n2_p1_BackS_R', RunTabLFZUX(2, '1', 'flag', 'back', true, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure Held_TabL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabL_OO_X_n2_p1_None_R', RunTabLOOX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p1_First_R', RunTabLOOX(2, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p1_Repl_R', RunTabLOOX(2, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p1_Back_R', RunTabLOOX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p1_BackS_R', RunTabLOOX(2, '1', 'flag', 'back', true, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabL_ZU_X_n2_p1_None_R', RunTabLZUX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_ZU_X_n2_p1_First_R', RunTabLZUX(2, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_ZU_X_n2_p1_Repl_R', RunTabLZUX(2, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_ZU_X_n2_p1_Back_R', RunTabLZUX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_ZU_X_n2_p1_BackS_R', RunTabLZUX(2, '1', 'flag', 'back', true, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure Changes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_X_n2_p1_NoneS_R', RunTextOOX(2, '1', 'none', 'no', true, false, false), 'row1 post2 #<R />;');
        Check(Observer, 'Text_OO_X_n2_p1_Keep_R', RunTextOOX(2, '1', 'flag', 'no', false, false, false), 'row1 post1 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_OO_X_n2_p1_FirstS_R', RunTextOOX(2, '1', 'none', 'other', true, false, false), 'row1 post1 #<R />;');
        Check(Observer, 'Text_OO_X_n2_p1_ReplS_R', RunTextOOX(2, '1', 'all', 'other', true, false, false), 'row1 post1 #<R />;');
        Check(Observer, 'Text_OO_X_n2_p1_Own_R', RunTextOOX(2, '1', 'none', 'own', false, false, false), 'row1 post1 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'Text_OO_X_n2_p1_OwnR_R', RunTextOOX(2, '1', 'all', 'own', false, false, false), 'row1 post1 #<R>;<C>;<I>1</I>;</C>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_NoneS_R', RunTabLFOOX(2, '1', 'none', 'no', true, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_Keep_R', RunTabLFOOX(2, '1', 'flag', 'no', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_FirstS_R', RunTabLFOOX(2, '1', 'none', 'other', true, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_ReplS_R', RunTabLFOOX(2, '1', 'all', 'other', true, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_Own_R', RunTabLFOOX(2, '1', 'none', 'own', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p1_OwnR_R', RunTabLFOOX(2, '1', 'all', 'own', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure MinOccurs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_ZO_X_n2_p1_None_R', RunTabLFZOX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZO_X_n2_p1_Back_R', RunTabLFZOX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OU_X_n2_p1_None_R', RunTabLFOUX(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OU_X_n2_p1_Back_R', RunTabLFOUX(2, '1', 'flag', 'back', false, false, false), 'par1/0 row1 row2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'Top_ZO_X_n2_p1_BackS_R', RunTopZOX(2, '1', 'flag', 'back', true, false, false), 'row1 post2 #');
        Check(Observer, 'Text_ZO_X_n2_p1_BackS_R', RunTextZOX(2, '1', 'flag', 'back', true, false, false), 'row1 post2 #<R />;');
        Observer.Verify();
    end;

    [Test]
    procedure OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_ZO_X_n1_p1_First_R', RunTabLFZOX(1, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZO_X_n1_p1_Repl_R', RunTabLFZOX(1, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZO_X_n1_p1_Back_R', RunTabLFZOX(1, '1', 'flag', 'back', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_ZO_X_n1_p1_First_R', RunTabLZOX(1, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n1_p1_First_R', RunTabLFOOX(1, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n1_p1_Repl_R', RunTabLFOOX(1, '1', 'all', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n1_p1_Back_R', RunTabLFOOX(1, '1', 'flag', 'back', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n1_p1_First_R', RunTabLOOX(1, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_X_n3_p1_None_R', RunTabLFOOX(3, '1', 'none', 'no', false, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n3_p1_First_R', RunTabLFOOX(3, '1', 'none', 'other', false, false, false), 'par1/0 row1 post3 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n3_p1_BackS_R', RunTabLFOOX(3, '1', 'flag', 'back', true, false, false), 'par1/0 row1 post2 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n3_p1_None_R', RunTabLFZUX(3, '1', 'none', 'no', false, false, false), 'par1/0 row1 row2 row3 post3 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;<C>;<I>3</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n3_p1_First_R', RunTabLFZUX(3, '1', 'none', 'other', false, false, false), 'par1/0 row1 row3 post3 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>3</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n3_p1_BackS_R', RunTabLFZUX(3, '1', 'flag', 'back', true, false, false), 'par1/0 row1 row2 row3 post3 #<R>;<P>;<K>1</K>;<C>;<I>2</I>;</C>;<C>;<I>3</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure NoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Top_ZO_X_n0_p1_None_R', RunTopZOX(0, '1', 'none', 'no', false, false, false), 'post0 #');
        Check(Observer, 'Top_OO_X_n0_p1_None_R', RunTopOOX(0, '1', 'none', 'no', false, false, false), 'post0 #<C>;<I>0</I>;</C>;');
        Check(Observer, 'Text_ZO_X_n0_p1_None_R', RunTextZOX(0, '1', 'none', 'no', false, false, false), 'post0 #<R />;');
        Check(Observer, 'Text_OO_X_n0_p1_None_R', RunTextOOX(0, '1', 'none', 'no', false, false, false), 'post0 #<R>;<C>;<I>0</I>;</C>;</R>;');
        Check(Observer, 'TabLF_ZO_X_n0_p1_None_R', RunTabLFZOX(0, '1', 'none', 'no', false, false, false), 'par1/0 post0 #<R>;<P>;<K>1</K>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n0_p1_None_R', RunTabLFOOX(0, '1', 'none', 'no', false, false, false), 'par1/0 post0 #<R>;<P>;<K>1</K>;<C>;<I>0</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OU_X_n0_p1_None_R', RunTabLFOUX(0, '1', 'none', 'no', false, false, false), 'par1/0 post0 #<R>;<P>;<K>1</K>;<C>;<I>0</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyParent_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_X_n2_p2E_None_R', RunTabNLOOX(2, '2E', 'none', 'no', false, false, true), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2E_None_D', RunTabNLOOX(2, '2E', 'none', 'no', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2E_First_R', RunTabNLOOX(2, '2E', 'none', 'other', false, false, true), 'par1/0 row1 par2/1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2E_First_D', RunTabNLOOX(2, '2E', 'none', 'other', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2E_Back_R', RunTabNLOOX(2, '2E', 'flag', 'back', false, false, true), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2E_Back_D', RunTabNLOOX(2, '2E', 'flag', 'back', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2E_BackS_R', RunTabNLOOX(2, '2E', 'flag', 'back', true, false, true), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2E_BackS_D', RunTabNLOOX(2, '2E', 'flag', 'back', true, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n1_p2E_First_R', RunTabNLOOX(1, '2E', 'none', 'other', false, false, true), 'par1/0 row1 par2/1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n1_p2E_First_D', RunTabNLOOX(1, '2E', 'none', 'other', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_ZO_X_n2_p2E_None_D', RunTabNLZOX(2, '2E', 'none', 'no', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;</P>;</R>;');
        Check(Observer, 'TabNL_ZO_X_n2_p2E_Back_D', RunTabNLZOX(2, '2E', 'flag', 'back', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;</P>;</R>;');
        Check(Observer, 'TabNL_OU_X_n2_p2E_None_D', RunTabNLOUX(2, '2E', 'none', 'no', false, true, true), 'par1 row1 row2 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OU_X_n2_p2E_Back_D', RunTabNLOUX(2, '2E', 'flag', 'back', false, true, true), 'par1 row1 row2 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyParent_TabLF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabLF_OO_X_n2_p2E_None_R', RunTabLFOOX(2, '2E', 'none', 'no', false, false, false), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2E_None_D', RunTabLFOOX(2, '2E', 'none', 'no', false, true, false), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2E_First_R', RunTabLFOOX(2, '2E', 'none', 'other', false, false, false), 'par1/0 row1 par2/1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2E_First_D', RunTabLFOOX(2, '2E', 'none', 'other', false, true, false), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2E_Back_R', RunTabLFOOX(2, '2E', 'flag', 'back', false, false, false), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2E_Back_D', RunTabLFOOX(2, '2E', 'flag', 'back', false, true, false), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2E_BackS_R', RunTabLFOOX(2, '2E', 'flag', 'back', true, false, false), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2E_BackS_D', RunTabLFOOX(2, '2E', 'flag', 'back', true, true, false), 'par1 row1 par2 #<R>;<P>;<K>1</K>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n1_p2E_First_R', RunTabLFOOX(1, '2E', 'none', 'other', false, false, false), 'par1/0 row1 par2/1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n1_p2E_First_D', RunTabLFOOX(1, '2E', 'none', 'other', false, true, false), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZO_X_n2_p2E_None_D', RunTabLFZOX(2, '2E', 'none', 'no', false, true, false), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;</P>;</R>;');
        Check(Observer, 'TabLF_ZO_X_n2_p2E_Back_D', RunTabLFZOX(2, '2E', 'flag', 'back', false, true, false), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;</P>;</R>;');
        Check(Observer, 'TabLF_OU_X_n2_p2E_None_D', RunTabLFOUX(2, '2E', 'none', 'no', false, true, false), 'par1 row1 row2 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OU_X_n2_p2E_Back_D', RunTabLFOUX(2, '2E', 'flag', 'back', false, true, false), 'par1 row1 row2 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyParent_TabL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabL_OO_X_n2_p2E_None_R', RunTabLOOX(2, '2E', 'none', 'no', false, false, true), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2E_None_D', RunTabLOOX(2, '2E', 'none', 'no', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2E_First_R', RunTabLOOX(2, '2E', 'none', 'other', false, false, true), 'par1/0 row1 par2/1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2E_First_D', RunTabLOOX(2, '2E', 'none', 'other', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2E_Back_R', RunTabLOOX(2, '2E', 'flag', 'back', false, false, true), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2E_Back_D', RunTabLOOX(2, '2E', 'flag', 'back', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2E_BackS_R', RunTabLOOX(2, '2E', 'flag', 'back', true, false, true), 'par1/0 row1 par2/2 post2 #<R>;<P>;<K>1</K>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2E_BackS_D', RunTabLOOX(2, '2E', 'flag', 'back', true, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n1_p2E_First_R', RunTabLOOX(1, '2E', 'none', 'other', false, false, true), 'par1/0 row1 par2/1 post1 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n1_p2E_First_D', RunTabLOOX(1, '2E', 'none', 'other', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_ZO_X_n2_p2E_None_D', RunTabLZOX(2, '2E', 'none', 'no', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;</P>;</R>;');
        Check(Observer, 'TabL_ZO_X_n2_p2E_Back_D', RunTabLZOX(2, '2E', 'flag', 'back', false, true, true), 'par1 row1 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;</P>;</R>;');
        Check(Observer, 'TabL_OU_X_n2_p2E_None_D', RunTabLOUX(2, '2E', 'none', 'no', false, true, true), 'par1 row1 row2 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OU_X_n2_p2E_Back_D', RunTabLOUX(2, '2E', 'flag', 'back', false, true, true), 'par1 row1 row2 par2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;<C>;<I>2</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>2</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondParent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OO_X_n2_p2R_None_R', RunTabNLOOX(2, '2R', 'none', 'no', false, false, false), 'par1/0 row1 par2/2 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2R_First_R', RunTabNLOOX(2, '2R', 'none', 'other', false, false, false), 'par1/0 row1 par2/11 row1 post11 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabNL_OO_X_n2_p2R_Back_R', RunTabNLOOX(2, '2R', 'flag', 'back', false, false, false), 'par1/0 row1 par2/2 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2R_None_R', RunTabLFOOX(2, '2R', 'none', 'no', false, false, false), 'par1/0 row1 par2/2 row11 post12 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>11</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2R_First_R', RunTabLFOOX(2, '2R', 'none', 'other', false, false, false), 'par1/0 row1 par2/1 row11 post11 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>11</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_OO_X_n2_p2R_Back_R', RunTabLFOOX(2, '2R', 'flag', 'back', false, false, false), 'par1/0 row1 par2/2 row11 post12 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>11</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2R_None_R', RunTabLOOX(2, '2R', 'none', 'no', false, false, false), 'par1/0 row1 par2/2 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2R_First_R', RunTabLOOX(2, '2R', 'none', 'other', false, false, false), 'par1/0 row1 par2/11 row1 post11 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabL_OO_X_n2_p2R_Back_R', RunTabLOOX(2, '2R', 'flag', 'back', false, false, false), 'par1/0 row1 par2/2 row1 post2 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>1</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n2_p2R_Repl_R', RunTabLFZUX(2, '2R', 'all', 'other', false, false, false), 'par1/0 row1 par2/1 row11 post11 #<R>;<P>;<K>1</K>;<C>;<I>1</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>11</I>;</C>;</P>;</R>;');
        Check(Observer, 'TabLF_ZU_X_n2_p2R_BackS_R', RunTabLFZUX(2, '2R', 'flag', 'back', true, false, false), 'par1/0 row1 row2 par2/2 row11 row12 post12 #<R>;<P>;<K>1</K>;<C>;<I>2</I>;</C>;</P>;<P>;<K>2</K>;<C>;<I>11</I>;</C>;<C>;<I>12</I>;</C>;</P>;</R>;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Top_OO_V_n2_p1_None_R', RunTopOOV(2, '1', 'none', 'no', false, false, false), 'row1 post2 #"1";');
        Check(Observer, 'Top_OO_V_n2_p1_Back_R', RunTopOOV(2, '1', 'flag', 'back', false, false, false), 'row1 post2 #"1";');
        Check(Observer, 'Text_OO_V_n2_p1_None_R', RunTextOOV(2, '1', 'none', 'no', false, false, false), 'row1 post2 #"1";');
        Check(Observer, 'Text_OO_V_n2_p1_Back_R', RunTextOOV(2, '1', 'flag', 'back', false, false, false), 'row1 post2 #"1";');
        Check(Observer, 'TabLF_OO_V_n2_p1_None_R', RunTabLFOOV(2, '1', 'none', 'no', false, false, false), 'par1/0 row1 post2 #"1","1";');
        Check(Observer, 'TabLF_OO_V_n2_p1_First_R', RunTabLFOOV(2, '1', 'none', 'other', false, false, false), 'par1/0 row1 post1 #"1","1";');
        Check(Observer, 'TabLF_OO_V_n2_p1_BackS_R', RunTabLFOOV(2, '1', 'flag', 'back', true, false, false), 'par1/0 row1 post2 #"1",;');
        Check(Observer, 'TabLF_OO_V_n2_p2E_None_R', RunTabLFOOV(2, '2E', 'none', 'no', false, false, false), 'par1/0 row1 par2/2 post2 #"1","1";"2",;');
        Check(Observer, 'TabLF_OO_V_n2_p2E_None_D', RunTabLFOOV(2, '2E', 'none', 'no', false, true, false), 'par1 row1 par2 #"1","1";"2",;');
        Check(Observer, 'TabLF_OO_V_n2_p2E_First_R', RunTabLFOOV(2, '2E', 'none', 'other', false, false, false), 'par1/0 row1 par2/1 post1 #"1","1";"2",;');
        Check(Observer, 'TabLF_OO_V_n2_p2E_First_D', RunTabLFOOV(2, '2E', 'none', 'other', false, true, false), 'par1 row1 par2 #"1","1";"2",;');
        Observer.Verify();
    end;

    local procedure RunTopOOV(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Top OO V";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTopOOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Top OO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTopZOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Top ZO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTopZUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Top ZU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOOV(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Text OO V";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Text OO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextZOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Text ZO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextZUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 Text ZU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabNL OO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabNL OU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLZOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabNL ZO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLZUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabNL ZU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOOV(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabLF OO V";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabLF OO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFOUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabLF OU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFZOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabLF ZO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLFZUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabLF ZU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLOOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabL OO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLOUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabL OU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLZOX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabL ZO X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabLZUX(Rows: Integer; Parents: Text; Start: Text; Action: Text; Skip: Boolean; OnlyDoc: Boolean; Empty2: Boolean): Text
    var
        S: Codeunit "REC FG1 R8 Set";
        V: XmlPort "REC FG1 R8 TabL ZU X";
        Blob: Record "REC FG1 R8 Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(Rows, Parents);
        S.Start(Start);
        Blob.Data.CreateOutStream(Os);
        V.Setup(Action, Skip, OnlyDoc, Empty2);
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
