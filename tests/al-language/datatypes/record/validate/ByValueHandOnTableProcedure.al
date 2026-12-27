// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table BVH Line (ByValueHandOnView.al); own objects 67886..67894 (BVH Tab Row, BVH Tab Reader,
//   BVH Tab Reads, BVH Tab Log, BVH Tab Card View, BVH Tab Card, BVH Tab List View, BVH Tab List, BVH Tab Tests)
// local object: the same matrix as the A_Validate_HopPage_* and A_Validate_HopRead_* cells of ByValueHandOnView.al, with a table procedure as the
//   callee of the by-value hand-on (al-runner issue 10500).
// Probe (al-runner issue 10500, runner pull request 10505): the OnValidate of the field Code of BVH Tab Row hands Rec on by value to a procedure of
//   its own table (Take(R: Record; Tag: Text), a plain call as in the cells of BVH Own Row), not to a helper codeunit. Take records what it sees.
//   - A_Validate_TabPage_*: the action of a page validates Code on its Rec: a card by OpenEdit, OpenView and OpenNew (the key typed too), with
//     and without a SourceTableView; a list by OpenEdit and OpenView after GoToKey, Next and Last; Page.Run and Page.RunModal (card and list,
//     a ModalPageHandler invokes the action) with a filtered and an unfiltered record (22 cells).
//   - A_Validate_TabRead_*: a helper codeunit reads a row (FindLast, Find('+'), Find('>'), Find('<'), Find('-'), FindFirst then Next, FindLast
//     then Next, Get + SetRecFilter with and without a FindFirst, FindFirst or FindLast then CalcFields) on a stored and on a temporary record
//     (rows 11 to 15), each without and with a group-0 filter, and validates (44 cells).
// Facts (observed on BC 29, two identical runs): in all 66 cells every value, view and filter of every slot ('page rec', 'copy', 'trigger rec',
//   'caller after') is the same as in the cell of the same name with the codeunit callee (A_Validate_Hop*): the copy has no filter in any group,
//   key Id ascending, group 0, the Count of the stored table and the row values of the caller's current row (also for a temporary Rec, where the
//   copy is not temporary); Rec in the trigger and the caller afterwards keep the page's or the helper's view. A_Validate_TabPage_CardSourceTableView_
//   OpenNewIdTyped: the key typed inserts the row; Rec counts 3 under the SourceTableView (rows 1 and 3 are Open, the new row 7 has the default
//   Status Open), the copy counts all 5 rows. Claim: the name of each test and its Observer.Expect lines are its claim; the tests carry no separate CLAIM line.
// BC versions: 27.5, 28.5, 29.0
// Objects of the cells A_Validate_TabPage_* and A_Validate_TabRead_* (al-runner issue 10500, round 3 of corpus pull request 2060):
// the same matrix as the A_Validate_TabPage_* and A_Validate_TabRead_* cells, but the OnValidate of Code hands Rec on by value to a
// procedure of its own table (Take, as the cells of BVH Own Row do), not to a helper codeunit. Own log (BVH Tab Log) and own test
// codeunit (BVH Tab Tests), so that the cells above stay unchanged.
table 67886 "BVH Tab Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("BVH Line".Amt where(RowId = field(Id)));
        }
        field(6; Code; Code[10])
        {
            trigger OnValidate()
            var
                Reader: Codeunit "BVH Tab Reader";
            begin
                Take(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    procedure Take(R: Record "BVH Tab Row"; Tag: Text)
    var
        Reader: Codeunit "BVH Tab Reader";
    begin
        Reader.Record(Tag, R);
    end;
}

codeunit 67889 "BVH Tab Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Put(Slot: Text; Value: Text)
    var
        Old: Text;
    begin
        if Entries.Get(Slot, Old) then
            Entries.Set(Slot, Old + ' | ' + Value)
        else
            Entries.Add(Slot, Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not raised)');
        Entries.Remove(Slot);
        exit(Value);
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;
}

codeunit 67887 "BVH Tab Reader"
{
    procedure Describe(var R: Record "BVH Tab Row"): Text
    var
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Result := 'ld=' + Format(R.AreFieldsLoaded(Name), 0, 9);
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result += ' temp=' + Format(R.IsTemporary(), 0, 9);
        Result += ' gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' grp=' + Format(Group) + ' n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending(), 0, 9);
        Result += ' mo=' + Format(WasMarkedOnly, 0, 9);
        Result += ' id=' + Format(R.Id) + ' name=' + R.Name + ' status=' + Format(R.Status, 0, 9) + ' amt=' + Format(R.Amount, 0, 9);
        Result += ' total=' + Format(R.Total, 0, 9) + ' code=' + R.Code + ' pos=' + R.GetPosition();
        exit(Result);
    end;

    local procedure Groups(var R: Record "BVH Tab Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVH Tab Row")
    var
        Log: Codeunit "BVH Tab Log";
    begin
        Log.Put(Slot, Describe(R));
        Log.Put(Slot + ' view', R.GetView());
    end;
}

// Reads a row of BVH Tab Row in the way Shape says, on a record variable of the procedure (Stored) or on a temporary one filled with the
// rows 11 (C-TEMP, Open) to 15 (E-TEMP, Posted) (Temp; the stored table has 4 rows), then validates Code in the helper. Group0Filter:
// SetRange(Status, Open) before the read. Shapes: 1 FindLast, 2 Find('+'), 3 Find('>') from Id 2 (12), 4 Find('<') from Id 2 (12),
// 5 Find('-'), 6 FindFirst then Next, 7 FindLast then Next (finds nothing), 8 Get(2) (12), SetRecFilter, FindFirst (the result is not
// checked: with Group0Filter it finds nothing), 9 Get(2) (12), SetRecFilter without a read, 10 FindFirst then CalcFields(Total),
// 11 FindLast then CalcFields(Total).
codeunit 67888 "BVH Tab Reads"
{
    var
        Reader: Codeunit "BVH Tab Reader";

    procedure Stored(Shape: Integer; Group0Filter: Boolean)
    var
        R: Record "BVH Tab Row";
    begin
        ReadShape(R, Shape, Group0Filter, 0);
        ValidateCode(R);
    end;

    procedure Temp(Shape: Integer; Group0Filter: Boolean)
    var
        R: Record "BVH Tab Row" temporary;
    begin
        AddRow(R, 11, 'C-TEMP', 0);
        AddRow(R, 12, 'B-TEMP', 1);
        AddRow(R, 13, 'A-TEMP', 0);
        AddRow(R, 14, 'D-TEMP', 1);
        AddRow(R, 15, 'E-TEMP', 1);
        ReadShape(R, Shape, Group0Filter, 10);
        ValidateCode(R);
    end;

    local procedure AddRow(var R: Record "BVH Tab Row" temporary; Id: Integer; Name: Text[20]; Status: Option)
    begin
        R.Init();
        R.Id := Id;
        R.Name := Name;
        R.Status := Status;
        R.Insert();
    end;

    local procedure ReadShape(var R: Record "BVH Tab Row"; Shape: Integer; Group0Filter: Boolean; Base: Integer)
    begin
        if Group0Filter then
            R.SetRange(Status, R.Status::Open);
        case Shape of
            1:
                R.FindLast();
            2:
                R.Find('+');
            3:
                begin
                    R.Id := Base + 2;
                    R.Find('>');
                end;
            4:
                begin
                    R.Id := Base + 2;
                    R.Find('<');
                end;
            5:
                R.Find('-');
            6:
                begin
                    R.FindFirst();
                    R.Next();
                end;
            7:
                begin
                    R.FindLast();
                    if R.Next() <> 0 then
                        exit;
                end;
            8:
                begin
                    R.Get(Base + 2);
                    R.SetRecFilter();
                    if R.FindFirst() then;
                end;
            9:
                begin
                    R.Get(Base + 2);
                    R.SetRecFilter();
                end;
            10:
                begin
                    R.FindFirst();
                    R.CalcFields(Total);
                end;
            11:
                begin
                    R.FindLast();
                    R.CalcFields(Total);
                end;
        end;
    end;

    local procedure ValidateCode(var R: Record "BVH Tab Row")
    begin
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;
}

page 67890 "BVH Tab Card View"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Tab Reader";
}

page 67891 "BVH Tab Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Tab Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Tab Reader";
}

page 67892 "BVH Tab List View"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Tab Reader";
}

page 67893 "BVH Tab List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Tab Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Tab Reader";
}

// Cells of the table procedure as the callee: the 22 page routes and the 44 row reads of the A_Validate_HopPage_* and A_Validate_HopRead_*
// cells, with BVH Tab Row whose Code.OnValidate hands Rec on by value to its own procedure Take. Slots: 'page rec' is the page's Rec
// when its action starts, 'copy' the by-value copy in Take, 'trigger rec' Rec in the trigger, 'caller after' Rec after the Validate.
// Rows 1 (C-NAME, Open), 2 (B-NAME, Posted), 3 (A-NAME, Open), 4 (D-NAME, Posted); the temporary record has the rows 11 to 15.
codeunit 67894 "BVH Tab Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BVH Tab Log";

    local procedure ObserveSlot(var Observer: Codeunit "Probe Observer"; Slot: Text)
    begin
        Observer.Observe(Slot, Log.Take(Slot));
        Observer.Observe(Slot + ' view', Log.Take(Slot + ' view'));
    end;

    [Test]
    procedure A_Validate_TabPage_CardSourceTableView_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card View";
    begin
        SeedTab();
        CardPage.OpenEdit();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_CardSourceTableView_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card View";
    begin
        SeedTab();
        CardPage.OpenView();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_CardSourceTableView_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card View";
    begin
        SeedTab();
        CardPage.OpenNew();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_CardSourceTableView_OpenNewIdTyped()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card View";
    begin
        SeedTab();
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card";
    begin
        SeedTab();
        CardPage.OpenEdit();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card";
    begin
        SeedTab();
        CardPage.OpenNew();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_Card_OpenNewIdTyped()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card";
    begin
        SeedTab();
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_CardSourceTableView_OpenEditGoToKey()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Tab Card View";
    begin
        SeedTab();
        CardPage.OpenEdit();
        CardPage.GoToKey(1);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_ListSourceTableView_OpenEditGoToKeySecondRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List View";
    begin
        SeedTab();
        ListPage.OpenEdit();
        ListPage.GoToKey(1);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_ListSourceTableView_OpenEditFirstRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List View";
    begin
        SeedTab();
        ListPage.OpenEdit();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_ListSourceTableView_OpenViewGoToKeySecondRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List View";
    begin
        SeedTab();
        ListPage.OpenView();
        ListPage.GoToKey(1);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_List_OpenEditGoToKeySecondRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List";
    begin
        SeedTab();
        ListPage.OpenEdit();
        ListPage.GoToKey(2);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_List_OpenEditFirstRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List";
    begin
        SeedTab();
        ListPage.OpenEdit();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_List_OpenEditNext()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List";
    begin
        SeedTab();
        ListPage.OpenEdit();
        ListPage.Next();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_List_OpenEditLast()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List";
    begin
        SeedTab();
        ListPage.OpenEdit();
        ListPage.Last();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code= pos=Id=CONST(4)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_List_OpenEditGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Tab List";
    begin
        SeedTab();
        ListPage.OpenEdit();
        ListPage.GoToKey(3);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabPage_List_RunFilteredGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Tab Row";
        ListPage: TestPage "BVH Tab List";
    begin
        SeedTab();
        Row.SetRange(Status, Row.Status::Open);
        ListPage.Trap();
        Page.Run(Page::"BVH Tab List", Row);
        ListPage.GoToKey(3);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TabCardHandler')]
    procedure A_Validate_TabPage_Card_RunModalFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Tab Row";
    begin
        SeedTab();
        Row.SetRange(Status, Row.Status::Open);
        Page.RunModal(Page::"BVH Tab Card", Row);
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TabCardHandler')]
    procedure A_Validate_TabPage_Card_RunModalFilteredAfterGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Tab Row";
    begin
        SeedTab();
        Row.SetRange(Status, Row.Status::Open);
        Row.Get(3);
        Page.RunModal(Page::"BVH Tab Card", Row);
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TabCardHandler')]
    procedure A_Validate_TabPage_Card_RunModalUnfilteredAfterGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Tab Row";
    begin
        SeedTab();
        Row.Get(2);
        Page.RunModal(Page::"BVH Tab Card", Row);
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TabListHandler')]
    procedure A_Validate_TabPage_List_RunModalFilteredGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Tab Row";
    begin
        SeedTab();
        Row.SetRange(Status, Row.Status::Open);
        Page.RunModal(Page::"BVH Tab List", Row);
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TabListHandler')]
    procedure A_Validate_TabPage_List_RunModalUnfilteredGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Tab Row";
    begin
        SeedTab();
        Page.RunModal(Page::"BVH Tab List", Row);
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(1, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(2, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindGreaterFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(3, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLessFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(4, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(5, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindFirstThenNext()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(6, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLastThenNextFails()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(7, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_GetSetRecFilterFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(8, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_GetSetRecFilterNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(9, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindFirstCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(10, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLastCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(11, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=17 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=17 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=17 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLast_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(1, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindPlus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(2, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindGreaterFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(3, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLessFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(4, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindMinus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(5, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindFirstThenNext_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(6, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLastThenNextFails_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(7, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_GetSetRecFilterFindFirst_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(8, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_GetSetRecFilterNoRead_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(9, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindFirstCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(10, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Stored_FindLastCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Stored(11, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=3 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=3 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=3 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(1, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(2, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindGreaterFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(3, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLessFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(4, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(5, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindFirstThenNext()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(6, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLastThenNextFails()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(7, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_GetSetRecFilterFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(8, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_GetSetRecFilterNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(9, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindFirstCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(10, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLastCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(11, false);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=13 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=13 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=13 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLast_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(1, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindPlus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(2, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindGreaterFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(3, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLessFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(4, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindMinus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(5, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindFirstThenNext_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(6, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLastThenNextFails_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(7, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_GetSetRecFilterFindFirst_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(8, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_GetSetRecFilterNoRead_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(9, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindFirstCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(10, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_TabRead_Temp_FindLastCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Tab Reads";
    begin
        SeedTab();
        Reads.Temp(11, true);
        ObserveTab(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure TabCardHandler(var ModalPage: TestPage "BVH Tab Card")
    begin
        ModalPage.ValidateCode.Invoke();
        ModalPage.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TabListHandler(var ModalPage: TestPage "BVH Tab List")
    begin
        ModalPage.GoToKey(3);
        ModalPage.ValidateCode.Invoke();
        ModalPage.OK().Invoke();
    end;

    // Rows 1 (C-NAME, Open), 2 (B-NAME, Posted), 3 (A-NAME, Open), 4 (D-NAME, Posted); lines: row 1 twice, rows 3 and 4, rows 11 and 15 (temporary ids).
    local procedure SeedTab()
    var
        Row: Record "BVH Tab Row";
        Line: Record "BVH Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        AddTabRow(1, 'C-NAME', 0, 30);
        AddTabRow(2, 'B-NAME', 1, 20);
        AddTabRow(3, 'A-NAME', 0, 10);
        AddTabRow(4, 'D-NAME', 1, 40);
        AddTabLine(1, 1, 5);
        AddTabLine(2, 1, 7);
        AddTabLine(3, 3, 3);
        AddTabLine(6, 4, 17);
        AddTabLine(4, 11, 11);
        AddTabLine(5, 15, 13);
        Log.Reset();
    end;

    local procedure AddTabRow(Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal)
    var
        Row: Record "BVH Tab Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure AddTabLine(Id: Integer; RowId: Integer; Amt: Decimal)
    var
        Line: Record "BVH Line";
    begin
        Line.Init();
        Line.Id := Id;
        Line.RowId := RowId;
        Line.Day := 1;
        Line.Amt := Amt;
        Line.Insert();
    end;

    local procedure ObserveTab(var Observer: Codeunit "Probe Observer"; WithPage: Boolean)
    begin
        if WithPage then
            ObserveSlot(Observer, 'page rec');
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveSlot(Observer, 'caller after');
    end;
}
