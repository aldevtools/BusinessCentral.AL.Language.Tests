// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud). TestPage; ModalPageHandler and PageHandler with a TestPage.
// local object: a find page (OnFindRecord and OnNextRecord pass through) with a ListPart and a page extension, a filter, the cursor off row 1 are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own objects 63360 to 63369
// Probe (al-runner issue 6924, runner PR 10951): the shape of base page "Item List" (find triggers, parts, extensions of the suite).
//   Base: find page, Editable false. Part: the same with a ListPart over a child table (2 rows per row, SubPageLink on the key) and a page
//   extension whose OnAfterGetRecord logs E<id>; the part logs P<id>.<seq> (OnAfterGetRecord) and Q<id>.<seq> (OnAfterGetCurrRecord). Cells:
//   41, 21 and 20 rows with OpenView, 41 rows with a lookup variable (also with SetTableView filter), GoToKey(5), GoToKey(30), three Next
//   calls, TestPage.Filter.SetFilter before Last(). A long log is read as its count, its first 14 entries, its last 16 entries and the
//   distinct row units in between (a row id is written #, the number in front of x is how often the unit occurs).
// Result (measured, identical on 27.5, 28.5 and 29.0): the walk of the find page with the extension's E<id> right after each R<id>; the part
//   runs only after C of the shown row (P.1;P.2;P.1;P.1;Q.1), not for rows that are only walked. Last() starts at the last row of the
//   window that is loaded: row 20, row 23 of a view filtered to '>=3&<>10', row 40 after GoToKey(30).
// BC versions: 27, 28, 29

table 63360 "WE Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 63366 "WE Child"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; ParentId; Integer) { DataClassification = SystemMetadata; }
        field(2; Seq; Integer) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; ParentId, Seq) { Clustered = true; } }
}

codeunit 63361 "WE Log"
{
    SingleInstance = true;
    var
        Entries: List of [Text];

    procedure Add(Entry: Text)
    begin
        Entries.Add(Entry);
    end;

    local procedure Join(From: Integer; UpTo: Integer) Result: Text
    var
        i: Integer;
    begin
        for i := From to UpTo do begin
            if Result <> '' then
                Result += ';';
            Result += Entries.Get(i);
        end;
    end;

    // The count, the first 14 and the last 16 entries, and the distinct row units in between (a unit starts at an R entry; its
    // row id is written as #), each with how often it occurs.
    procedure Take() Result: Text
    var
        Units: Dictionary of [Text, Integer];
        Unit: Text;
        UnitKey: Text;
        i: Integer;
        n: Integer;
        Id: Text;
        Starts: List of [Integer];
        j: Integer;
        Count: Integer;
    begin
        n := Entries.Count();
        if n <= 30 then
            Result := Format(n) + ':' + Join(1, n)
        else begin
            for i := 1 to n do
                if IsRow(Entries.Get(i)) then
                    Starts.Add(i);
            for j := 3 to Starts.Count() - 3 do begin
                Id := CopyStr(Entries.Get(Starts.Get(j)), 2);
                if j < Starts.Count() then
                    Unit := Join(Starts.Get(j), Starts.Get(j + 1) - 1)
                else
                    Unit := Join(Starts.Get(j), n);
                Unit := Unit.Replace(Id, '#');
                if Units.Get(Unit, Count) then
                    Units.Set(Unit, Count + 1)
                else
                    Units.Add(Unit, 1);
            end;
            Result := Format(n) + ' head=' + Join(1, 14) + ' tail=' + Join(n - 15, n) + ' units(' + Format(Units.Count()) + ')';
            foreach UnitKey in Units.Keys() do
                Result += ' [' + Format(Units.Get(UnitKey)) + 'x ' + UnitKey + ']';
        end;
        Clear(Entries);
    end;

    local procedure IsRow(Entry: Text): Boolean
    var
        Dummy: Integer;
    begin
        exit((CopyStr(Entry, 1, 1) = 'R') and Evaluate(Dummy, CopyStr(Entry, 2)));
    end;
}

page 63367 "WE Kids"
{
    PageType = ListPart;
    SourceTable = "WE Child";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentId; Rec.ParentId) { ApplicationArea = All; }
                field(Seq; Rec.Seq) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('P' + Format(Rec.ParentId) + '.' + Format(Rec.Seq));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Q' + Format(Rec.ParentId) + '.' + Format(Rec.Seq));
    end;

    var
        Log: Codeunit "WE Log";
}

page 63362 "WE F Base"
{
    PageType = List;
    SourceTable = "WE Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WE Log";
}

page 63363 "WE F Part"
{
    PageType = List;
    SourceTable = "WE Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Kids; "WE Kids") { ApplicationArea = All; SubPageLink = ParentId = field(Id); }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WE Log";
}

pageextension 63368 "WE F Part Ext" extends "WE F Part"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('E' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WE Log";
}

codeunit 63369 "WE T4 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "WE Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "WE Row";
        Child: Record "WE Child";
        i: Integer;
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
            Child.Init();
            Child.ParentId := i;
            Child.Seq := 1;
            Child.Insert();
            Child.Seq := 2;
            Child.Insert();
        end;
        Log.Take();
    end;

    [Test]
    procedure Part_OpenView_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Part_OpenView_41).
    var
        P: TestPage "WE F Part";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '72 head=F(=><)=Yes;R1;E1;N(1)=1;R2;E2;N(1)=1;R3;E3;N(1)=1;R4;E4;N(1)=1;R5 tail=E19;N(1)=1;R20;E20;R1;E1;N(-1)=0;F(=)=Yes;R1;E1;C1;P1.1;P1.2;P1.1;P1.1;Q1.1 units(1) [17x R#;E#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '75 head=R20;E20;N(1)=1;R21;E21;N(1)=1;R22;E22;N(1)=1;R23;E23;N(1)=1;R24;E24 tail=N(1)=1;R40;E40;N(1)=1;R41;E41;N(1)=0;F(=)=Yes;R41;E41;C41;P41.1;P41.2;P41.1;P41.1;Q41.1 units(1) [18x R#;E#;N(1)=1]');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_OpenView_20()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Part_OpenView_20).
    var
        P: TestPage "WE F Part";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '72 head=F(=><)=Yes;R1;E1;N(1)=1;R2;E2;N(1)=1;R3;E3;N(1)=1;R4;E4;N(1)=1;R5 tail=E19;N(1)=1;R20;E20;R1;E1;N(-1)=0;F(=)=Yes;R1;E1;C1;P1.1;P1.2;P1.1;P1.1;Q1.1 units(1) [17x R#;E#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '20');
        Observer.Expect('log', '14:R20;E20;N(1)=0;R20;E20;F(=)=Yes;R20;E20;C20;P20.1;P20.2;P20.1;P20.1;Q20.1');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_OpenView_21()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Part_OpenView_21).
    var
        P: TestPage "WE F Part";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '72 head=F(=><)=Yes;R1;E1;N(1)=1;R2;E2;N(1)=1;R3;E3;N(1)=1;R4;E4;N(1)=1;R5 tail=E19;N(1)=1;R20;E20;R1;E1;N(-1)=0;F(=)=Yes;R1;E1;C1;P1.1;P1.2;P1.1;P1.1;Q1.1 units(1) [17x R#;E#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '21');
        Observer.Expect('log', '15:R20;E20;N(1)=1;R21;E21;N(1)=0;F(=)=Yes;R21;E21;C21;P21.1;P21.2;P21.1;P21.1;Q21.1');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Base_OpenView_20()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_OpenView_20).
    var
        P: TestPage "WE F Base";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '45 head=F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7 tail=R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1 units(1) [17x R#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '20');
        Observer.Expect('log', '6:R20;N(1)=0;R20;F(=)=Yes;R20;C20');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Base_OpenView_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_OpenView_41).
    var
        P: TestPage "WE F Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '45 head=F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7 tail=R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1 units(1) [17x R#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47 head=R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1 tail=N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41 units(1) [18x R#;N(1)=1]');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Base_GoToKey5_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_GoToKey5_41).
    var
        P: TestPage "WE F Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(5)));
        Observer.Observe('logGoto', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '45 head=F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7 tail=R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1 units(1) [17x R#;N(1)=1]');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('logGoto', '16:R2;F(=)=Yes;R2;C2;R3;F(=)=Yes;R3;C3;R4;F(=)=Yes;R4;C4;R5;F(=)=Yes;R5;C5');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47 head=R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1 tail=N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41 units(1) [18x R#;N(1)=1]');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Base_GoToKey30_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_GoToKey30_41).
    var
        P: TestPage "WE F Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(30)));
        Observer.Observe('logGoto', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '45 head=F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7 tail=R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1 units(1) [17x R#;N(1)=1]');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('logGoto', '157 head=R2;F(=)=Yes;R2;C2;R3;F(=)=Yes;R3;C3;R4;F(=)=Yes;R4;C4;R5;F(=)=Yes tail=R27;F(=)=Yes;R27;C27;R28;F(=)=Yes;R28;C28;R29;F(=)=Yes;R29;C29;R30;F(=)=Yes;R30;C30 units(4) [27x R#;F(=)=Yes] [26x R#;C#] [20x R#;N(1)=1] [1x R#]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '7:R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Base_Next3_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_Next3_41).
    var
        P: TestPage "WE F Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        P.Next(); P.Next(); P.Next();
        Observer.Observe('logGoto', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '45 head=F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7 tail=R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1 units(1) [17x R#;N(1)=1]');
        Observer.Expect('logGoto', '12:R2;F(=)=Yes;R2;C2;R3;F(=)=Yes;R3;C3;R4;F(=)=Yes;R4;C4');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47 head=R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1 tail=N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41 units(1) [18x R#;N(1)=1]');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Base_Filter_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_Filter_41).
    var
        P: TestPage "WE F Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        P.Filter.SetFilter(Id, '>=3&<>10');
        Observer.Observe('logFilter', Log.Take());
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '45 head=F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7 tail=R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1 units(1) [17x R#;N(1)=1]');
        Observer.Expect('logFilter', '44 head=F(-)=Yes;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9 tail=N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;R3;F(=)=Yes;R3;C3 units(1) [17x R#;N(1)=1]');
        Observer.Expect('firstShown', '3');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '41 head=R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1 tail=N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41 units(1) [15x R#;N(1)=1]');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_GoToKey5_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Part_GoToKey5_41).
    var
        P: TestPage "WE F Part";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(5)));
        Observer.Observe('logGoto', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '72 head=F(=><)=Yes;R1;E1;N(1)=1;R2;E2;N(1)=1;R3;E3;N(1)=1;R4;E4;N(1)=1;R5 tail=E19;N(1)=1;R20;E20;R1;E1;N(-1)=0;F(=)=Yes;R1;E1;C1;P1.1;P1.2;P1.1;P1.1;Q1.1 units(1) [17x R#;E#;N(1)=1]');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('logGoto', '44 head=R2;E2;F(=)=Yes;R2;E2;C2;P2.1;P2.2;P2.1;P2.1;Q2.1;R3;E3;F(=)=Yes tail=P4.1;P4.2;P4.1;P4.1;Q4.1;R5;E5;F(=)=Yes;R5;E5;C5;P5.1;P5.2;P5.1;P5.1;Q5.1 units(2) [2x R#;E#;F(=)=Yes] [1x R#;E#;C#;P#.1;P#.2;P#.1;P#.1;Q#.1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '75 head=R20;E20;N(1)=1;R21;E21;N(1)=1;R22;E22;N(1)=1;R23;E23;N(1)=1;R24;E24 tail=N(1)=1;R40;E40;N(1)=1;R41;E41;N(1)=0;F(=)=Yes;R41;E41;C41;P41.1;P41.2;P41.1;P41.1;Q41.1 units(1) [18x R#;E#;N(1)=1]');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_Filter_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Part_Filter_41).
    var
        P: TestPage "WE F Part";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        P.Filter.SetFilter(Id, '>=3&<>10');
        Observer.Observe('logFilter', Log.Take());
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '72 head=F(=><)=Yes;R1;E1;N(1)=1;R2;E2;N(1)=1;R3;E3;N(1)=1;R4;E4;N(1)=1;R5 tail=E19;N(1)=1;R20;E20;R1;E1;N(-1)=0;F(=)=Yes;R1;E1;C1;P1.1;P1.2;P1.1;P1.1;Q1.1 units(1) [17x R#;E#;N(1)=1]');
        Observer.Expect('logFilter', '71 head=F(-)=Yes;R3;E3;N(1)=1;R4;E4;N(1)=1;R5;E5;N(1)=1;R6;E6;N(1)=1;R7 tail=R22;E22;N(1)=1;R23;E23;R3;E3;F(=)=Yes;R3;E3;C3;P3.1;P3.2;P3.1;P3.1;Q3.1 units(1) [17x R#;E#;N(1)=1]');
        Observer.Expect('firstShown', '3');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '66 head=R23;E23;N(1)=1;R24;E24;N(1)=1;R25;E25;N(1)=1;R26;E26;N(1)=1;R27;E27 tail=N(1)=1;R40;E40;N(1)=1;R41;E41;N(1)=0;F(=)=Yes;R41;E41;C41;P41.1;P41.2;P41.1;P41.1;Q41.1 units(1) [15x R#;E#;N(1)=1]');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlePart')]
    procedure Part_LookupVar_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Part_LookupVar_41).
    var
        List: Page "WE F Part";
        Row: Record "WE Row";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '72 head=F(=>)=Yes;R1;E1;N(1)=1;R2;E2;N(1)=1;R3;E3;N(1)=1;R4;E4;N(1)=1;R5 tail=E19;N(1)=1;R20;E20;R1;E1;N(-1)=0;F(=)=Yes;R1;E1;C1;P1.1;P1.2;P1.1;P1.1;Q1.1 units(1) [17x R#;E#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '75 head=R20;E20;N(1)=1;R21;E21;N(1)=1;R22;E22;N(1)=1;R23;E23;N(1)=1;R24;E24 tail=N(1)=1;R40;E40;N(1)=1;R41;E41;N(1)=0;F(=)=Yes;R41;E41;C41;P41.1;P41.2;P41.1;P41.1;Q41.1 units(1) [18x R#;E#;N(1)=1]');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlePart(var P: TestPage "WE F Part")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandleBase')]
    procedure Base_LookupVar_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_LookupVar_41).
    var
        List: Page "WE F Base";
        Row: Record "WE Row";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45 head=F(=>)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7 tail=R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1 units(1) [17x R#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47 head=R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1 tail=N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41 units(1) [18x R#;N(1)=1]');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleBase(var P: TestPage "WE F Base")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandleBase')]
    procedure Base_LookupVarFilter_41()
    // CLAIM: Item walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell Base_LookupVarFilter_41).
    var
        List: Page "WE F Base";
        Row: Record "WE Row";
        Action: Action;
    begin
        Initialize(41);
        Row.SetFilter(Id, '>=3&<>10');
        List.SetTableView(Row);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45 head=F(=>)=Yes;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9 tail=R18;N(1)=1;R19;N(1)=1;R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;R3;N(-1)=0;F(=)=Yes;R3;C3 units(1) [17x R#;N(1)=1]');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '41 head=R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1 tail=N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41 units(1) [15x R#;N(1)=1]');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;
}
