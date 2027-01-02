// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 67940..67946
// local object: a ListPart on a temporary table and the host page shapes over it are what is under test.
// Probe, measured the same on BC 27.5, 28.5 and 29.0 (follow-up of PartRefillByHostValidate.al in pull request 3349; al-runner issue 13065): a Card host's control over a page variable fills the
//   temporary rows of its ListPart again with another number of rows. Which rows does the part show next?
// Cells: a host whose OnAfterGetRecord fills the part and a host with a SubPageLink; row counts 3 to 0, 0 to 2, 3 to 2,
//   3 to 25, 25 to 2, 25 to 30, and a lookup instead of SetValue,
//   also on a host with neither.
// Not measured: CurrPage.Update, a stored part, a part with other read triggers, a host that is not a Card, a fill from an
//   action, a part standing on another row than the first when it is filled, a fill that leaves the rows as they were, a host with both an
//   OnAfterGetRecord and a SubPageLink at these counts, SetValue on a host with neither, a read of the part between two fills of one test.

table 67940 "PAG RN Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 67941 "PAG RN Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Header No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Num; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Computed; Integer) { }
    }

    keys
    {
        key(PK; "Header No.", "Line No.") { Clustered = true; }
    }
}

page 67940 "PAG RN Lines"
{
    PageType = ListPart;
    SourceTable = "PAG RN Line";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Num; Rec.Num) { ApplicationArea = All; }
                field(Computed; Rec.Computed) { ApplicationArea = All; }
            }
        }
    }

    // Computed is never stored: only the page's read of a row sets it.
    trigger OnAfterGetRecord()
    begin
        Rec.Computed := Rec.Qty * 10;
    end;

    // Rows 1..Count, Qty = Count * 100 + row number, so another count changes every value.
    procedure Fill(Count: Integer)
    var
        i: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll(false);
        for i := 1 to Count do begin
            Rec.Init();
            Rec."Header No." := 'H';
            Rec."Line No." := i * 10000;
            Rec.Num := i;
            Rec.Qty := Count * 100 + i;
            Rec.Insert(false);
        end;
        if Rec.FindSet() then;
    end;
}

page 67941 "PAG RN Read Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '2';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

page 67942 "PAG RN Linked Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '25';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

page 67943 "PAG RN Lookup None Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '0';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

page 67945 "PAG RN Bare Many Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '25';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

page 67946 "PAG RN Bare None Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '0';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

codeunit 67944 "PAG RN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Read_FilledWithNoRows_ShowsNone()
    // CLAIM: after SetValue on a host that fills the part in OnAfterGetRecord, the part shows no row.
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure Read_NoneThenTwoRows_ShowsTwo()
    // CLAIM: filled with no rows and then with 2, after SetValue on a host that fills the part in OnAfterGetRecord, the part shows the 2 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        Card.RowCount.SetValue(2);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=2010 2=2020 ');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FewerRows_ShowsTwo()
    // CLAIM: filled with 3 rows and then with 2, after SetValue on a host that fills the part in OnAfterGetRecord, the part shows the 2 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(2);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=2010 2=2020 ');
        Observer.Verify();
    end;

    [Test]
    procedure Read_TwentyFiveRows_ShowsAll()
    // CLAIM: after SetValue on a host that fills the part in OnAfterGetRecord, the part shows the 25 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=25010 2=25020 3=25030 4=25040 5=25050 6=25060 7=25070 8=25080 9=25090 10=25100 11=25110 12=25120 13=25130 14=25140 15=25150 16=25160 17=25170 18=25180 19=25190 20=25200 21=25210 22=25220 23=25230 24=25240 25=25250 ');
        Observer.Verify();
    end;

    [Test]
    procedure Read_TwentyFiveThenTwo_ShowsTwo()
    // CLAIM: filled with 25 rows and then with 2, after SetValue on a host that fills the part in OnAfterGetRecord, the part shows the 2 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(2);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=2010 2=2020 ');
        Observer.Verify();
    end;

    [Test]
    procedure Read_TwentyFiveThenThirty_ShowsThirty()
    // CLAIM: after SetValue on a host that fills the part in OnAfterGetRecord, the part shows the 30 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(30);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=30010 2=30020 3=30030 4=30040 5=30050 6=30060 7=30070 8=30080 9=30090 10=30100 11=30110 12=30120 13=30130 14=30140 15=30150 16=30160 17=30170 18=30180 19=30190 20=30200 21=30210 22=30220 23=30230 24=30240 25=30250 26=30260 27=30270 28=30280 29=30290 30=30300 ');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_FilledWithNoRows_ShowsNone()
    // CLAIM: after SetValue on a host with a SubPageLink, the part shows no row.
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_NoneThenTwoRows_ShowsTwo()
    // CLAIM: filled with no rows and then with 2, after SetValue on a host with a SubPageLink, the part shows the 2 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        Card.RowCount.SetValue(2);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=2010 2=2020 ');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_FewerRows_ShowsTwo()
    // CLAIM: filled with 3 rows and then with 2, after SetValue on a host with a SubPageLink, the part shows the 2 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(2);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=2010 2=2020 ');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_TwentyFiveRows_ShowsAll()
    // CLAIM: after SetValue on a host with a SubPageLink, the part shows the 25 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=25010 2=25020 3=25030 4=25040 5=25050 6=25060 7=25070 8=25080 9=25090 10=25100 11=25110 12=25120 13=25130 14=25140 15=25150 16=25160 17=25170 18=25180 19=25190 20=25200 21=25210 22=25220 23=25230 24=25240 25=25250 ');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_TwentyFiveThenTwo_ShowsTwo()
    // CLAIM: filled with 25 rows and then with 2, after SetValue on a host with a SubPageLink, the part shows the 2 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(2);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=2010 2=2020 ');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_TwentyFiveThenThirty_ShowsThirty()
    // CLAIM: after SetValue on a host with a SubPageLink, the part shows the 30 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(30);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Expect('rows', '1=30010 2=30020 3=30030 4=30040 5=30050 6=30060 7=30070 8=30080 9=30090 10=30100 11=30110 12=30120 13=30130 14=30140 15=30150 16=30160 17=30170 18=30180 19=30190 20=30200 21=30210 22=30220 23=30230 24=30240 25=30250 26=30260 27=30270 28=30280 29=30290 30=30300 ');
        Observer.Verify();
    end;

    [Test]
    procedure Read_LookupTwoRows_ShowsTwo()
    // CLAIM: after a Lookup() on a host that fills the part in OnAfterGetRecord, the part shows the 2 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Expect('count', '2');
        Observer.Expect('rows', '1=2010 2=2020 ');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_LookupTwentyFive_ShowsAll()
    // CLAIM: after a Lookup() on a host with a SubPageLink, the part shows the 25 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Expect('count', '25');
        Observer.Expect('rows', '1=25010 2=25020 3=25030 4=25040 5=25050 6=25060 7=25070 8=25080 9=25090 10=25100 11=25110 12=25120 13=25130 14=25140 15=25150 16=25160 17=25170 18=25180 19=25190 20=25200 21=25210 22=25220 23=25230 24=25240 25=25250 ');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_LookupNoRows_ShowsNone()
    // CLAIM: after a Lookup() on a host with a SubPageLink, the part shows no row.
    var
        Card: TestPage "PAG RN Lookup None Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsNone(Card) then
            Observer.ObserveError('error');
        Observer.Expect('count', '0');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_LookupTwentyFive_ShowsAll()
    // CLAIM: after a Lookup() on a host with neither OnAfterGetRecord nor SubPageLink, the part shows the 25 rows of the last fill, each with OnAfterGetRecord's value.
    var
        Card: TestPage "PAG RN Bare Many Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsBareMany(Card) then
            Observer.ObserveError('error');
        Observer.Expect('count', '25');
        Observer.Expect('rows', '1=25010 2=25020 3=25030 4=25040 5=25050 6=25060 7=25070 8=25080 9=25090 10=25100 11=25110 12=25120 13=25130 14=25140 15=25150 16=25160 17=25170 18=25180 19=25190 20=25200 21=25210 22=25220 23=25230 24=25240 25=25250 ');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_LookupNoRows_ShowsNone()
    // CLAIM: after a Lookup() on a host with neither OnAfterGetRecord nor SubPageLink, the part shows no row.
    var
        Card: TestPage "PAG RN Bare None Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsBareNone(Card) then
            Observer.ObserveError('error');
        Observer.Expect('count', '0');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Header: Record "PAG RN Header";
    begin
        Header.DeleteAll();
        Header."No." := 'H';
        Header.Insert();
        // The pages of one test run in transactions of their own.
        Commit();
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsRead(var Card: TestPage "PAG RN Read Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsLinked(var Card: TestPage "PAG RN Linked Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsNone(var Card: TestPage "PAG RN Lookup None Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsBareMany(var Card: TestPage "PAG RN Bare Many Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsBareNone(var Card: TestPage "PAG RN Bare None Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;
}
