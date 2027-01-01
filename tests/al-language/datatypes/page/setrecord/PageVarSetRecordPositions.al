// Facts: SetRecord of a record of another table on a Page variable that has not run copies the values by position: a table
// with more fields, with other field types, with Text against Code, with an Enum against an Option, and what stays readable.
// A step string is run letter by letter: V SetTableView(Grp = 1); B SetRecord(own row); 2 4 5 6 SetRecord(record of the More,
// Mixed, Text or Enumed table); D N C O R page procedures that read Rec; g G GetRecord.
// Not asserted, because BC raises a .NET exception: a table with only one field, a FlowField at another position, a read of a
// field whose position holds another type, and SystemId after a table with more fields.
// Values were measured on BC 28.5; the other versions are checked by the corpus CI matrix.
table 61959 "LT PVQ Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { InitValue = 'iv'; }
        field(3; Grp; Integer) { InitValue = 4; }
        field(4; Opt; Option) { OptionMembers = a,b,c; }
        field(5; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("LT PVQ Row"); }
        field(6; Amt; Decimal) { }
        field(7; Pic; Blob) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 61960 "LT PVQ More"
{
    fields
    {
        field(21; A; Code[20]) { }
        field(22; B; Text[30]) { }
        field(23; C; Integer) { }
        field(24; D; Option) { OptionMembers = x,y,z; }
        field(25; E; Integer) { }
        field(26; F; Decimal) { }
        field(27; G; Blob) { }
        field(28; H; Text[30]) { }
        field(29; I; Integer) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 61961 "LT PVQ Mixed"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Integer) { }
        field(3; C; Integer) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 61962 "LT PVQ Text"
{
    fields
    {
        field(1; A; Text[20]) { }
        field(2; B; Code[30]) { }
        field(3; C; Integer) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

enum 61800 "LT PVQ Enum"
{
    value(0; p) { }
    value(1; q) { }
    value(2; r) { }
}

table 61963 "LT PVQ Enumed"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
        field(3; C; Integer) { }
        field(4; D; Enum "LT PVQ Enum") { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

page 62284 "LT PVQ Card"
{
    PageType = Card;
    SourceTable = "LT PVQ Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(StrSubstNo('%1/%2/%3/%4/%5/%6[%7] ', Rec."No.", Rec.Name, Rec.Grp, Rec.Opt, Rec.Cnt, Rec.Amt, Rec.GetFilters())); end;
    procedure N(): Text begin exit(Rec."No." + ' '); end;
    procedure C(): Text begin exit(Format(Rec.Grp) + ' '); end;
    procedure O(): Text begin exit(Format(Rec.Opt) + ' '); end;
    procedure R(): Text
    var
        Ref: RecordRef;
    begin
        Ref.GetTable(Rec);
        exit(StrSubstNo('%1:%2 ', Ref.Name(), Ref.Field(1).Value()));
    end;
}

codeunit 62110 "LT PVQ Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        R: Record "LT PVQ Row";
        F: Record "LT PVQ Row";
        G: Record "LT PVQ Row";
        More: Record "LT PVQ More";
        Mixed: Record "LT PVQ Mixed";
        Txt: Record "LT PVQ Text";
        Enumed: Record "LT PVQ Enumed";

    local procedure Init()
    var
        Out: OutStream;
    begin
        R.Reset();
        R.DeleteAll();
        Clear(R);
        R."No." := 'B';
        R.Name := 'second';
        R.Grp := 2;
        R.Insert();
        F.Reset();
        Clear(F);
        F.SetRange(Grp, 1);
        Clear(G);
        More.DeleteAll();
        Clear(More);
        More.A := 'M1';
        More.B := 'more';
        More.C := 7;
        More.D := More.D::z;
        More.E := 55;
        More.F := 6.5;
        More.G.CreateOutStream(Out);
        Out.WriteText('x');
        More.H := 'extra';
        More.I := 99;
        More.Insert();
        Mixed.A := 'X1';
        Mixed.B := 5;
        Mixed.C := 6;
        Txt.A := 'low';
        Txt.B := 'CODE';
        Txt.C := 8;
        Enumed.A := 'E1';
        Enumed.B := 'enum';
        Enumed.C := 9;
        Enumed.D := Enumed.D::q;
        Commit();
    end;

    local procedure Check(Steps: Text; Expected: Text)
    var
        P: Page "LT PVQ Card";
        I: Integer;
        O: Text;
    begin
        Init();
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V': P.SetTableView(F);
                'B': P.SetRecord(R);
                '2': P.SetRecord(More);
                '4': P.SetRecord(Mixed);
                '5': P.SetRecord(Txt);
                '6': P.SetRecord(Enumed);
                'D': O += P.D();
                'N': O += P.N();
                'C': O += P.C();
                'O': O += P.O();
                'R': O += P.R();
                'G': begin P.GetRecord(G); O += StrSubstNo('g=%1/%2/%3/%4/%5/%6[%7] ', G."No.", G.Name, G.Grp, G.Opt, G.Cnt, G.Amt, G.GetFilters()); end;
                'g': begin P.GetRecord(G); O += 'g=' + G."No." + ' '; end;
            end;
        Assert.AreEqual(Expected, O.Trim(), 'steps ' + Steps);
    end;

    [Test] procedure NeverSetRec_HasInitValues() begin Check('D', '/iv/4/a/0/0[]'); end;
    [Test] procedure ViewNeverSetRec_HasInitValuesAndViewFilter() begin Check('VD', '/iv/4/a/0/0[Grp: 1]'); end;
    [Test] procedure MoreFields_CodeCopiedByPosition() begin Check('V2N', 'M1'); end;
    [Test] procedure MoreFields_RecordRefNamesPageTable() begin Check('V2R', 'LT PVQ Row:M1'); end;
    [Test] procedure MoreFields_OptionShowsSourceMember() begin Check('V2O', 'z'); end;
    [Test] procedure MoreFields_ThenOwnRecord_ReadsOwnValues() begin Check('VB2BD', 'B/second/2/a/0/0[Grp: 1]'); end;
    [Test] procedure MixedTypes_CodeReadable() begin Check('V4N', 'X1'); end;
    [Test] procedure MixedTypes_IntegerReadable() begin Check('V4C', '6'); end;
    [Test] procedure MixedTypes_GetRecordGivesCode() begin Check('V4g', 'g=X1'); end;
    [Test] procedure MixedTypes_NothingRead_NoError() begin Check('V4', ''); end;
    [Test] procedure MixedTypes_CodeThenInteger() begin Check('VB4NC', 'X1 6'); end;
    [Test] procedure MixedTypes_ThenOwnRecord_ReadsOwnValues() begin Check('VB4BD', 'B/second/2/a/0/0[Grp: 1]'); end;
    [Test] procedure MixedTypes_RecordRefReadable() begin Check('V4R', 'LT PVQ Row:X1'); end;
    [Test] procedure TextTypes_IntegerReadable() begin Check('V5C', '8'); end;
    [Test] procedure EnumField_CodeReadable() begin Check('V6N', 'E1'); end;
    [Test] procedure EnumField_OptionReadsEnumValue() begin Check('V6O', 'q'); end;
    [Test] procedure OwnRecordThenEnumTable_RecAndGetRecord() begin Check('VB6DG', 'E1/enum/9/q/0/0[Grp: 1] g=E1/enum/9/q/0/0[]'); end;
}
