// Facts: SetRecord of a record of another table on a Page variable that has not run: a longer text value, and field numbers
// the page's table does not have. Also GetRecord without any SetRecord, and in lookup mode.
// A step string is run letter by letter: V SetTableView(Grp = 1); B SetRecord(own row); Z SetRecord(a record with a text value
// longer than the page table's field); E SetRecord(a record with field numbers 11 and 12); K LookupMode(true); D a page
// procedure that reads Rec; G GetRecord. A value is No/Name/Grp[filters].
// Not asserted: other field types at the same numbers, where BC raises a .NET exception when the page reads Rec.
// Values were measured on BC 28.5; the other versions are checked by the corpus CI matrix.
table 61956 "LT PVO Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 61957 "LT PVO Long"
{
    fields
    {
        field(1; First; Code[20]) { }
        field(2; Second; Text[50]) { }
    }
    keys { key(PK; First) { Clustered = true; } }
}

table 61958 "LT PVO None"
{
    fields
    {
        field(11; First; Code[20]) { }
        field(12; Second; Text[30]) { }
    }
    keys { key(PK; First) { Clustered = true; } }
}

page 62283 "LT PVO Card"
{
    PageType = Card;
    SourceTable = "LT PVO Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(StrSubstNo('%1/%2/%3[%4] ', Rec."No.", Rec.Name, Rec.Grp, Rec.GetFilters())); end;
}

codeunit 62109 "LT PVO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        R: Record "LT PVO Row";
        F: Record "LT PVO Row";
        G: Record "LT PVO Row";
        TooLong: Record "LT PVO Long";
        NoField: Record "LT PVO None";

    local procedure Init()
    begin
        R.Reset();
        R.DeleteAll();
        Clear(R);
        R."No." := 'B';
        R.Name := 'second';
        R.Grp := 2;
        R.Insert();
        Commit();
        F.Reset();
        Clear(F);
        F.SetRange(Grp, 1);
        Clear(G);
        TooLong.First := 'L1';
        TooLong.Second := '1234567890123456789012345678901234567890';
        NoField.First := 'N1';
        NoField.Second := 'none';
    end;

    [TryFunction]
    local procedure Play(Steps: Text; var O: Text)
    var
        P: Page "LT PVO Card";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V': P.SetTableView(F);
                'B': P.SetRecord(R);
                'Z': P.SetRecord(TooLong);
                'E': P.SetRecord(NoField);
                'K': P.LookupMode(true);
                'D': O += P.D();
                'G': begin P.GetRecord(G); O += StrSubstNo('g=%1/%2/%3[%4] ', G."No.", G.Name, G.Grp, G.GetFilters()); end;
            end;
    end;

    local procedure Check(Steps: Text; Expected: Text)
    var
        O: Text;
    begin
        Init();
        ClearLastError();
        if not Play(Steps, O) then
            O += '!' + GetLastErrorText();
        Assert.AreEqual(Expected, O.Trim(), 'steps ' + Steps);
    end;

    [Test]
    procedure OtherTable_LongerTextValue_CopiedWhole()
    begin
        Check('ZD', 'L1/1234567890123456789012345678901234567890/0[]');
        Check('VBZD', 'L1/1234567890123456789012345678901234567890/0[Grp: 1]');
        Check('VBZG', 'g=L1/1234567890123456789012345678901234567890/0[]');
    end;

    [Test]
    procedure OtherTable_OtherFieldNumbers_CopiedByPosition()
    begin
        Check('ED', 'N1/none/0[]');
        Check('VBED', 'N1/none/0[Grp: 1]');
        Check('VBEG', 'g=N1/none/0[]');
    end;

    [Test]
    procedure NoSetRecord_PageRecAndGetRecordAreBlank()
    begin
        Check('D', '//0[]');
        Check('G', 'g=//0[]');
        Check('DG', '//0[] g=//0[]');
        Check('KG', 'g=//0[]');
    end;

    [Test]
    procedure LookupMode_SetRecord_GetRecordGivesRecord()
    begin
        Check('VKBG', 'g=B/second/2[]');
        Check('BKG', 'g=B/second/2[]');
    end;
}
