// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); WEQ Row (table 76410), WEQ Temp Worksheet (page 76411) from WorksheetEnumEqFilter.al; own
//   objects 78900-78903 (WOE Temp WS Act, WOE Temp WS Open, WOE Temp WS Shown, WOE Tests)
//   and 78904-78909, 78917 (table WOE Hist Line, enum WOE Ten Type, pages WOE Hist WS Plain, Props, Ctls, Full, FactBox, Full RO)
// Probe: from al-runner issue 6924 (an outside reporter's search Worksheet over a temporary table, opened with OpenEdit; an action fills the
//   rows; the test filters a Boolean field with '=0' and '=1', then walks the rows). WorksheetEnumEqFilter.al measured OpenView only; this
//   file measures OpenEdit and OpenView on four Worksheets over the temporary table WEQ Row (rows 1 Quote No, 2 Order No, 3 Invoice Yes,
//   4 Order Yes):
//   - WEQ Temp Worksheet: Editable = false, action Fill, IsHist without a control (the existing page);
//   - WOE Temp WS Act: editable, action Fill, IsHist without a control;
//   - WOE Temp WS Shown: editable, action Fill, IsHist with a control;
//   - WOE Temp WS Open: editable, fills the rows in OnOpenPage, no action.
// Area: TestPage.Filter.SetFilter(IsHist, text) then GetFilter and a walk with First()/Next() (id:name per row, 'none' when First() is false).
//   AfterFill: Fill, then '=0', '=1', '0', '1'. BeforeFill: the filter first ('=0', '=1'), then Fill. GoToKey: Fill, filter, then GoToKey(3)
//   and GoToKey(1) ('=1' and '=0'), each followed by the current Id.
// local object: the page shapes (Worksheet, SourceTableTemporary, a Boolean field with or without a control) are what the test checks.
// What BC did: see the assertions (measured by the pull request's CI run).
// Not measured: a subscriber in another app on the page events of the search Worksheet (the partner Purchase page has one; a
//   separate cross-app cell).
// BC versions: 27.5, 28.5, 29.0

page 78900 "WOE Temp WS Act"
{
    PageType = Worksheet;
    SourceTable = "WEQ Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WOE Temp WS Act';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 78901 "WOE Temp WS Open"
{
    PageType = Worksheet;
    SourceTable = "WEQ Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WOE Temp WS Open';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FourRows();
        if Rec.FindFirst() then;
    end;
}

page 78902 "WOE Temp WS Shown"
{
    PageType = Worksheet;
    SourceTable = "WEQ Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WOE Temp WS Shown';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

codeunit 78903 "WOE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "WEQ Row";
    begin
        Row.DeleteAll();
        ClearLastError();
    end;

    local procedure WalkEq(var P: TestPage "WEQ Temp Worksheet"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetFEq(var P: TestPage "WEQ Temp Worksheet"; FilterText: Text)
    begin
        P.Filter.SetFilter(IsHist, FilterText);
    end;

    [TryFunction]
    local procedure GoKeyEq(var P: TestPage "WEQ Temp Worksheet"; KeyValue: Integer)
    begin
        P.GoToKey(KeyValue);
    end;

    local procedure Err(): Text
    begin
        exit('error=' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure AfterEq(Mode: Text; FilterText: Text): Text
    var
        P: TestPage "WEQ Temp Worksheet";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        ClearLastError();
        if SetFEq(P, FilterText) then
            Result := 'filter=' + P.Filter.GetFilter(IsHist) + ' rows=' + WalkEq(P)
        else
            Result := Err();
        P.Close();
        exit(Result);
    end;

    local procedure BeforeEq(Mode: Text; FilterText: Text): Text
    var
        P: TestPage "WEQ Temp Worksheet";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        ClearLastError();
        if not SetFEq(P, FilterText) then begin
            Result := Err();
            P.Close();
            exit(Result);
        end;
        P.Fill.Invoke();
        Result := 'filter=' + P.Filter.GetFilter(IsHist) + ' rows=' + WalkEq(P);
        P.Close();
        exit(Result);
    end;

    local procedure GoToEq(Mode: Text; FilterText: Text; KeyValue: Integer): Text
    var
        P: TestPage "WEQ Temp Worksheet";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        ClearLastError();
        if not SetFEq(P, FilterText) then begin
            Result := Err();
            P.Close();
            exit(Result);
        end;
        Result := 'filter=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if GoKeyEq(P, KeyValue) then
            Result += ' goto=ok cur=' + P.IdCtl.Value()
        else
            Result += ' goto=' + Err();
        Result += ' rows=' + WalkEq(P);
        P.Close();
        exit(Result);
    end;

    local procedure WalkAct(var P: TestPage "WOE Temp WS Act"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetFAct(var P: TestPage "WOE Temp WS Act"; FilterText: Text)
    begin
        P.Filter.SetFilter(IsHist, FilterText);
    end;

    [TryFunction]
    local procedure GoKeyAct(var P: TestPage "WOE Temp WS Act"; KeyValue: Integer)
    begin
        P.GoToKey(KeyValue);
    end;

    local procedure AfterAct(Mode: Text; FilterText: Text): Text
    var
        P: TestPage "WOE Temp WS Act";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        ClearLastError();
        if SetFAct(P, FilterText) then
            Result := 'filter=' + P.Filter.GetFilter(IsHist) + ' rows=' + WalkAct(P)
        else
            Result := Err();
        P.Close();
        exit(Result);
    end;

    local procedure BeforeAct(Mode: Text; FilterText: Text): Text
    var
        P: TestPage "WOE Temp WS Act";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        ClearLastError();
        if not SetFAct(P, FilterText) then begin
            Result := Err();
            P.Close();
            exit(Result);
        end;
        P.Fill.Invoke();
        Result := 'filter=' + P.Filter.GetFilter(IsHist) + ' rows=' + WalkAct(P);
        P.Close();
        exit(Result);
    end;

    local procedure GoToAct(Mode: Text; FilterText: Text; KeyValue: Integer): Text
    var
        P: TestPage "WOE Temp WS Act";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        ClearLastError();
        if not SetFAct(P, FilterText) then begin
            Result := Err();
            P.Close();
            exit(Result);
        end;
        Result := 'filter=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if GoKeyAct(P, KeyValue) then
            Result += ' goto=ok cur=' + P.IdCtl.Value()
        else
            Result += ' goto=' + Err();
        Result += ' rows=' + WalkAct(P);
        P.Close();
        exit(Result);
    end;

    local procedure WalkShown(var P: TestPage "WOE Temp WS Shown"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetFShown(var P: TestPage "WOE Temp WS Shown"; FilterText: Text)
    begin
        P.Filter.SetFilter(IsHist, FilterText);
    end;

    [TryFunction]
    local procedure GoKeyShown(var P: TestPage "WOE Temp WS Shown"; KeyValue: Integer)
    begin
        P.GoToKey(KeyValue);
    end;

    local procedure AfterShown(Mode: Text; FilterText: Text): Text
    var
        P: TestPage "WOE Temp WS Shown";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        ClearLastError();
        if SetFShown(P, FilterText) then
            Result := 'filter=' + P.Filter.GetFilter(IsHist) + ' rows=' + WalkShown(P)
        else
            Result := Err();
        P.Close();
        exit(Result);
    end;

    local procedure BeforeShown(Mode: Text; FilterText: Text): Text
    var
        P: TestPage "WOE Temp WS Shown";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        ClearLastError();
        if not SetFShown(P, FilterText) then begin
            Result := Err();
            P.Close();
            exit(Result);
        end;
        P.Fill.Invoke();
        Result := 'filter=' + P.Filter.GetFilter(IsHist) + ' rows=' + WalkShown(P);
        P.Close();
        exit(Result);
    end;

    local procedure GoToShown(Mode: Text; FilterText: Text; KeyValue: Integer): Text
    var
        P: TestPage "WOE Temp WS Shown";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        ClearLastError();
        if not SetFShown(P, FilterText) then begin
            Result := Err();
            P.Close();
            exit(Result);
        end;
        Result := 'filter=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if GoKeyShown(P, KeyValue) then
            Result += ' goto=ok cur=' + P.IdCtl.Value()
        else
            Result += ' goto=' + Err();
        Result += ' rows=' + WalkShown(P);
        P.Close();
        exit(Result);
    end;

    local procedure WalkOpen(var P: TestPage "WOE Temp WS Open"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetFOpen(var P: TestPage "WOE Temp WS Open"; FilterText: Text)
    begin
        P.Filter.SetFilter(IsHist, FilterText);
    end;

    [TryFunction]
    local procedure GoKeyOpen(var P: TestPage "WOE Temp WS Open"; KeyValue: Integer)
    begin
        P.GoToKey(KeyValue);
    end;

    local procedure AfterOpen(Mode: Text; FilterText: Text): Text
    var
        P: TestPage "WOE Temp WS Open";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();

        ClearLastError();
        if SetFOpen(P, FilterText) then
            Result := 'filter=' + P.Filter.GetFilter(IsHist) + ' rows=' + WalkOpen(P)
        else
            Result := Err();
        P.Close();
        exit(Result);
    end;

    local procedure GoToOpen(Mode: Text; FilterText: Text; KeyValue: Integer): Text
    var
        P: TestPage "WOE Temp WS Open";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();

        ClearLastError();
        if not SetFOpen(P, FilterText) then begin
            Result := Err();
            P.Close();
            exit(Result);
        end;
        Result := 'filter=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if GoKeyOpen(P, KeyValue) then
            Result += ' goto=ok cur=' + P.IdCtl.Value()
        else
            Result += ' goto=' + Err();
        Result += ' rows=' + WalkOpen(P);
        P.Close();
        exit(Result);
    end;


    [Test]
    procedure AfterFill_Eq_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterEq('Edit', '=0'));
        Observer.Observe('after|=1', AfterEq('Edit', '=1'));
        Observer.Observe('after|0', AfterEq('Edit', '0'));
        Observer.Observe('after|1', AfterEq('Edit', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFill_Eq_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('before|=0', BeforeEq('Edit', '=0'));
        Observer.Observe('before|=1', BeforeEq('Edit', '=1'));
        Observer.Expect('before|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('before|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Eq_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToEq('Edit', '=1', 3));
        Observer.Observe('goto|=1|1', GoToEq('Edit', '=1', 1));
        Observer.Observe('goto|=0|1', GoToEq('Edit', '=0', 1));
        Observer.Observe('goto|=0|3', GoToEq('Edit', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Verify();
    end;

    [Test]
    procedure AfterFill_Eq_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterEq('View', '=0'));
        Observer.Observe('after|=1', AfterEq('View', '=1'));
        Observer.Observe('after|0', AfterEq('View', '0'));
        Observer.Observe('after|1', AfterEq('View', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFill_Eq_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('before|=0', BeforeEq('View', '=0'));
        Observer.Observe('before|=1', BeforeEq('View', '=1'));
        Observer.Expect('before|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('before|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Eq_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToEq('View', '=1', 3));
        Observer.Observe('goto|=1|1', GoToEq('View', '=1', 1));
        Observer.Observe('goto|=0|1', GoToEq('View', '=0', 1));
        Observer.Observe('goto|=0|3', GoToEq('View', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,');
        Observer.Verify();
    end;

    [Test]
    procedure AfterFill_Act_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterAct('Edit', '=0'));
        Observer.Observe('after|=1', AfterAct('Edit', '=1'));
        Observer.Observe('after|0', AfterAct('Edit', '0'));
        Observer.Observe('after|1', AfterAct('Edit', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,0:,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFill_Act_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('before|=0', BeforeAct('Edit', '=0'));
        Observer.Observe('before|=1', BeforeAct('Edit', '=1'));
        Observer.Expect('before|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('before|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Act_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToAct('Edit', '=1', 3));
        Observer.Observe('goto|=1|1', GoToAct('Edit', '=1', 1));
        Observer.Observe('goto|=0|1', GoToAct('Edit', '=0', 1));
        Observer.Observe('goto|=0|3', GoToAct('Edit', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure AfterFill_Act_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterAct('View', '=0'));
        Observer.Observe('after|=1', AfterAct('View', '=1'));
        Observer.Observe('after|0', AfterAct('View', '0'));
        Observer.Observe('after|1', AfterAct('View', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,0:,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFill_Act_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('before|=0', BeforeAct('View', '=0'));
        Observer.Observe('before|=1', BeforeAct('View', '=1'));
        Observer.Expect('before|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('before|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Act_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToAct('View', '=1', 3));
        Observer.Observe('goto|=1|1', GoToAct('View', '=1', 1));
        Observer.Observe('goto|=0|1', GoToAct('View', '=0', 1));
        Observer.Observe('goto|=0|3', GoToAct('View', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure AfterFill_Shown_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterShown('Edit', '=0'));
        Observer.Observe('after|=1', AfterShown('Edit', '=1'));
        Observer.Observe('after|0', AfterShown('Edit', '0'));
        Observer.Observe('after|1', AfterShown('Edit', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,0:,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFill_Shown_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('before|=0', BeforeShown('Edit', '=0'));
        Observer.Observe('before|=1', BeforeShown('Edit', '=1'));
        Observer.Expect('before|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('before|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Shown_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToShown('Edit', '=1', 3));
        Observer.Observe('goto|=1|1', GoToShown('Edit', '=1', 1));
        Observer.Observe('goto|=0|1', GoToShown('Edit', '=0', 1));
        Observer.Observe('goto|=0|3', GoToShown('Edit', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure AfterFill_Shown_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterShown('View', '=0'));
        Observer.Observe('after|=1', AfterShown('View', '=1'));
        Observer.Observe('after|0', AfterShown('View', '0'));
        Observer.Observe('after|1', AfterShown('View', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,0:,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFill_Shown_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('before|=0', BeforeShown('View', '=0'));
        Observer.Observe('before|=1', BeforeShown('View', '=1'));
        Observer.Expect('before|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('before|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Shown_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToShown('View', '=1', 3));
        Observer.Observe('goto|=1|1', GoToShown('View', '=1', 1));
        Observer.Observe('goto|=0|1', GoToShown('View', '=0', 1));
        Observer.Observe('goto|=0|3', GoToShown('View', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure AfterFill_Open_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterOpen('Edit', '=0'));
        Observer.Observe('after|=1', AfterOpen('Edit', '=1'));
        Observer.Observe('after|0', AfterOpen('Edit', '0'));
        Observer.Observe('after|1', AfterOpen('Edit', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,0:,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Open_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToOpen('Edit', '=1', 3));
        Observer.Observe('goto|=1|1', GoToOpen('Edit', '=1', 1));
        Observer.Observe('goto|=0|1', GoToOpen('Edit', '=0', 1));
        Observer.Observe('goto|=0|3', GoToOpen('Edit', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure AfterFill_Open_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after|=0', AfterOpen('View', '=0'));
        Observer.Observe('after|=1', AfterOpen('View', '=1'));
        Observer.Observe('after|0', AfterOpen('View', '0'));
        Observer.Observe('after|1', AfterOpen('View', '1'));
        Observer.Expect('after|=0', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|=1', 'filter= rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('after|0', 'filter=No rows=1:R1,2:R2,0:,');
        Observer.Expect('after|1', 'filter=Yes rows=3:R3,4:R4,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKey_Open_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('goto|=1|3', GoToOpen('View', '=1', 3));
        Observer.Observe('goto|=1|1', GoToOpen('View', '=1', 1));
        Observer.Observe('goto|=0|1', GoToOpen('View', '=0', 1));
        Observer.Observe('goto|=0|3', GoToOpen('View', '=0', 3));
        Observer.Expect('goto|=1|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=1|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|1', 'filter= goto=ok cur=1 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Expect('goto|=0|3', 'filter= goto=ok cur=3 rows=1:R1,2:R2,3:R3,4:R4,0:,');
        Observer.Verify();
    end;
    local procedure WalkPlain(var P: TestPage "WOE Hist WS Plain"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetHPlain(var P: TestPage "WOE Hist WS Plain"; Fld: Integer; FilterText: Text)
    begin
        case Fld of
            0:
                P.Filter.SetFilter(IsHist, FilterText);
            1:
                P.Filter.SetFilter(DocType, FilterText);
            2:
                P.Filter.SetFilter(PDocType, FilterText);
            3:
                P.Filter.SetFilter(TType, FilterText);
        end;
    end;

    local procedure GetHPlain(var P: TestPage "WOE Hist WS Plain"; Fld: Integer): Text
    begin
        if Fld = 1 then
            exit(P.Filter.GetFilter(DocType));
        if Fld = 3 then
            exit(P.Filter.GetFilter(TType));
        exit(P.Filter.GetFilter(PDocType));
    end;

    // The partner sequence: OpenEdit or OpenView, optionally SetValue on the filter controls, the action, First and a value read,
    // then '=0' or '=1' on IsHist (no control), '=Order' on an Enum field with a control, a walk, '<>Order' on it (GetFilter returns the ordinal: '<>1' for the base Enums on 27.5, 28.5 and 29.0, '<>4' for WOE Ten Type), a walk.
    local procedure HistPlain(Mode: Text; HistText: Text; Fld: Integer): Text
    var
        P: TestPage "WOE Hist WS Plain";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Result := 'first=' + Format(P.First()) + ':' + P.IdCtl.Value();
        ClearLastError();
        if not SetHPlain(P, 0, HistText) then begin
            Result += ' hist=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' hist=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if not SetHPlain(P, Fld, '=Order') then begin
            Result += ' eq=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' eq=' + GetHPlain(P, Fld) + ' rows=' + WalkPlain(P);
        ClearLastError();
        if SetHPlain(P, Fld, '<>Order') then
            Result += ' ne=' + GetHPlain(P, Fld) + ' rows=' + WalkPlain(P)
        else
            Result += ' ne=' + Err();
        P.Close();
        exit(Result);
    end;

    local procedure WalkProps(var P: TestPage "WOE Hist WS Props"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetHProps(var P: TestPage "WOE Hist WS Props"; Fld: Integer; FilterText: Text)
    begin
        case Fld of
            0:
                P.Filter.SetFilter(IsHist, FilterText);
            1:
                P.Filter.SetFilter(DocType, FilterText);
            2:
                P.Filter.SetFilter(PDocType, FilterText);
            3:
                P.Filter.SetFilter(TType, FilterText);
        end;
    end;

    local procedure GetHProps(var P: TestPage "WOE Hist WS Props"; Fld: Integer): Text
    begin
        if Fld = 1 then
            exit(P.Filter.GetFilter(DocType));
        if Fld = 3 then
            exit(P.Filter.GetFilter(TType));
        exit(P.Filter.GetFilter(PDocType));
    end;

    // The partner sequence: OpenEdit or OpenView, optionally SetValue on the filter controls, the action, First and a value read,
    // then '=0' or '=1' on IsHist (no control), '=Order' on an Enum field with a control, a walk, '<>Order' on it (GetFilter returns the ordinal: '<>1' for the base Enums on 27.5, 28.5 and 29.0, '<>4' for WOE Ten Type), a walk.
    local procedure HistProps(Mode: Text; HistText: Text; Fld: Integer): Text
    var
        P: TestPage "WOE Hist WS Props";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Result := 'first=' + Format(P.First()) + ':' + P.IdCtl.Value();
        ClearLastError();
        if not SetHProps(P, 0, HistText) then begin
            Result += ' hist=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' hist=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if not SetHProps(P, Fld, '=Order') then begin
            Result += ' eq=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' eq=' + GetHProps(P, Fld) + ' rows=' + WalkProps(P);
        ClearLastError();
        if SetHProps(P, Fld, '<>Order') then
            Result += ' ne=' + GetHProps(P, Fld) + ' rows=' + WalkProps(P)
        else
            Result += ' ne=' + Err();
        P.Close();
        exit(Result);
    end;

    local procedure WalkCtls(var P: TestPage "WOE Hist WS Ctls"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetHCtls(var P: TestPage "WOE Hist WS Ctls"; Fld: Integer; FilterText: Text)
    begin
        case Fld of
            0:
                P.Filter.SetFilter(IsHist, FilterText);
            1:
                P.Filter.SetFilter(DocType, FilterText);
            2:
                P.Filter.SetFilter(PDocType, FilterText);
            3:
                P.Filter.SetFilter(TType, FilterText);
        end;
    end;

    local procedure GetHCtls(var P: TestPage "WOE Hist WS Ctls"; Fld: Integer): Text
    begin
        if Fld = 1 then
            exit(P.Filter.GetFilter(DocType));
        if Fld = 3 then
            exit(P.Filter.GetFilter(TType));
        exit(P.Filter.GetFilter(PDocType));
    end;

    // The partner sequence: OpenEdit or OpenView, optionally SetValue on the filter controls, the action, First and a value read,
    // then '=0' or '=1' on IsHist (no control), '=Order' on an Enum field with a control, a walk, '<>Order' on it (GetFilter returns the ordinal: '<>1' for the base Enums on 27.5, 28.5 and 29.0, '<>4' for WOE Ten Type), a walk.
    local procedure HistCtls(Mode: Text; HistText: Text; Fld: Integer; SetCtls: Boolean): Text
    var
        P: TestPage "WOE Hist WS Ctls";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        if SetCtls then begin
            P.OrderFld.SetValue(true);
            P.CustFld.SetValue('C1');
            P.RefFld.SetValue('');
        end;
        P.Fill.Invoke();
        Result := 'first=' + Format(P.First()) + ':' + P.IdCtl.Value();
        ClearLastError();
        if not SetHCtls(P, 0, HistText) then begin
            Result += ' hist=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' hist=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if not SetHCtls(P, Fld, '=Order') then begin
            Result += ' eq=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' eq=' + GetHCtls(P, Fld) + ' rows=' + WalkCtls(P);
        ClearLastError();
        if SetHCtls(P, Fld, '<>Order') then
            Result += ' ne=' + GetHCtls(P, Fld) + ' rows=' + WalkCtls(P)
        else
            Result += ' ne=' + Err();
        P.Close();
        exit(Result);
    end;

    local procedure WalkFull(var P: TestPage "WOE Hist WS Full"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetHFull(var P: TestPage "WOE Hist WS Full"; Fld: Integer; FilterText: Text)
    begin
        case Fld of
            0:
                P.Filter.SetFilter(IsHist, FilterText);
            1:
                P.Filter.SetFilter(DocType, FilterText);
            2:
                P.Filter.SetFilter(PDocType, FilterText);
            3:
                P.Filter.SetFilter(TType, FilterText);
        end;
    end;

    local procedure GetHFull(var P: TestPage "WOE Hist WS Full"; Fld: Integer): Text
    begin
        if Fld = 1 then
            exit(P.Filter.GetFilter(DocType));
        if Fld = 3 then
            exit(P.Filter.GetFilter(TType));
        exit(P.Filter.GetFilter(PDocType));
    end;

    // The partner sequence: OpenEdit or OpenView, optionally SetValue on the filter controls, the action, First and a value read,
    // then '=0' or '=1' on IsHist (no control), '=Order' on an Enum field with a control, a walk, '<>Order' on it (GetFilter returns the ordinal: '<>1' for the base Enums on 27.5, 28.5 and 29.0, '<>4' for WOE Ten Type), a walk.
    local procedure HistFull(Mode: Text; HistText: Text; Fld: Integer; SetCtls: Boolean): Text
    var
        P: TestPage "WOE Hist WS Full";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        if SetCtls then begin
            P.OrderFld.SetValue(true);
            P.CustFld.SetValue('C1');
            P.RefFld.SetValue('');
        end;
        P.Fill.Invoke();
        Result := 'first=' + Format(P.First()) + ':' + P.IdCtl.Value();
        ClearLastError();
        if not SetHFull(P, 0, HistText) then begin
            Result += ' hist=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' hist=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if not SetHFull(P, Fld, '=Order') then begin
            Result += ' eq=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' eq=' + GetHFull(P, Fld) + ' rows=' + WalkFull(P);
        ClearLastError();
        if SetHFull(P, Fld, '<>Order') then
            Result += ' ne=' + GetHFull(P, Fld) + ' rows=' + WalkFull(P)
        else
            Result += ' ne=' + Err();
        P.Close();
        exit(Result);
    end;

    local procedure WalkFullRo(var P: TestPage "WOE Hist WS Full RO"): Text
    var
        Rows: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Rows += P.IdCtl.Value() + ':' + P.NameCtl.Value() + ',';
        until not P.Next();
        exit(Rows);
    end;

    [TryFunction]
    local procedure SetHFullRo(var P: TestPage "WOE Hist WS Full RO"; Fld: Integer; FilterText: Text)
    begin
        case Fld of
            0:
                P.Filter.SetFilter(IsHist, FilterText);
            1:
                P.Filter.SetFilter(DocType, FilterText);
            2:
                P.Filter.SetFilter(PDocType, FilterText);
            3:
                P.Filter.SetFilter(TType, FilterText);
        end;
    end;

    local procedure GetHFullRo(var P: TestPage "WOE Hist WS Full RO"; Fld: Integer): Text
    begin
        if Fld = 1 then
            exit(P.Filter.GetFilter(DocType));
        if Fld = 3 then
            exit(P.Filter.GetFilter(TType));
        exit(P.Filter.GetFilter(PDocType));
    end;

    [TryFunction]
    local procedure SetCtlsFullRo(var P: TestPage "WOE Hist WS Full RO")
    begin
        P.OrderFld.SetValue(true);
        P.CustFld.SetValue('C1');
        P.RefFld.SetValue('');
    end;

    // The partner sequence on the Full shape whose OnOpenPage sets CurrPage.Editable := false: OpenEdit or OpenView, optionally
    // SetValue on the filter controls (in a TryFunction, its outcome is part of the result: 'set=ok' or the error), the action, First and a value read,
    // then '=0' or '=1' on IsHist (no control), '=Order' on an Enum field with a control, a walk, '<>Order' on it (GetFilter returns the ordinal: '<>1' for the base Enums on 27.5, 28.5 and 29.0, '<>4' for WOE Ten Type), a walk.
    local procedure HistFullRo(Mode: Text; HistText: Text; Fld: Integer; SetCtls: Boolean): Text
    var
        P: TestPage "WOE Hist WS Full RO";
        Result: Text;
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        if SetCtls then begin
            ClearLastError();
            if SetCtlsFullRo(P) then
                Result := 'set=ok '
            else
                Result := 'set=' + Err() + ' ';
        end;
        P.Fill.Invoke();
        Result += 'first=' + Format(P.First()) + ':' + P.IdCtl.Value();
        ClearLastError();
        if not SetHFullRo(P, 0, HistText) then begin
            Result += ' hist=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' hist=' + P.Filter.GetFilter(IsHist);
        ClearLastError();
        if not SetHFullRo(P, Fld, '=Order') then begin
            Result += ' eq=' + Err();
            P.Close();
            exit(Result);
        end;
        Result += ' eq=' + GetHFullRo(P, Fld) + ' rows=' + WalkFullRo(P);
        ClearLastError();
        if SetHFullRo(P, Fld, '<>Order') then
            Result += ' ne=' + GetHFullRo(P, Fld) + ' rows=' + WalkFullRo(P)
        else
            Result += ' ne=' + Err();
        P.Close();
        exit(Result);
    end;

    [Test]
    procedure HistPlain_EqText_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|doc', HistPlain('Edit', '=0', 1));
        Observer.Observe('=1|doc', HistPlain('Edit', '=1', 1));
        Observer.Observe('=0|pdoc', HistPlain('Edit', '=0', 2));
        Observer.Observe('=1|pdoc', HistPlain('Edit', '=1', 2));
        Observer.Expect('=0|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4,0:, ne=<>1 rows=1:R1,3:R3,0:,');
        Observer.Expect('=1|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4,0:, ne=<>1 rows=1:R1,3:R3,0:,');
        Observer.Expect('=0|pdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4,0:, ne=<>1 rows=1:R1,3:R3,0:,');
        Observer.Expect('=1|pdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4,0:, ne=<>1 rows=1:R1,3:R3,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure HistProps_EqText_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|doc', HistProps('Edit', '=0', 1));
        Observer.Observe('=1|doc', HistProps('Edit', '=1', 1));
        Observer.Observe('=0|pdoc', HistProps('Edit', '=0', 2));
        Observer.Observe('=1|pdoc', HistProps('Edit', '=1', 2));
        Observer.Expect('=0|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=0|pdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|pdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

    [Test]
    procedure HistCtls_EqText_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|doc', HistCtls('Edit', '=0', 1, false));
        Observer.Observe('=1|doc', HistCtls('Edit', '=1', 1, false));
        Observer.Observe('=0|doc|set', HistCtls('Edit', '=0', 1, true));
        Observer.Observe('=1|doc|set', HistCtls('Edit', '=1', 1, true));
        Observer.Observe('=1|pdoc|set', HistCtls('Edit', '=1', 2, true));
        Observer.Expect('=0|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=0|doc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|pdoc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

    [Test]
    procedure HistFull_EqText_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|doc', HistFull('Edit', '=0', 1, false));
        Observer.Observe('=1|doc', HistFull('Edit', '=1', 1, false));
        Observer.Observe('=0|doc|set', HistFull('Edit', '=0', 1, true));
        Observer.Observe('=1|doc|set', HistFull('Edit', '=1', 1, true));
        Observer.Observe('=1|pdoc|set', HistFull('Edit', '=1', 2, true));
        Observer.Expect('=0|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=0|doc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|pdoc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

    [Test]
    procedure HistFull_EqText_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|doc|view', HistFull('View', '=0', 1, false));
        Observer.Observe('=1|doc|view', HistFull('View', '=1', 1, false));
        Observer.Expect('=0|doc|view', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc|view', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

    [Test]
    procedure HistPlain_TenEnum_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // A local Enum with 10 members, Order at ordinal 4 (not 1 as in Service and Purchase Document Type).
        Initialize();
        Observer.Observe('=0|tdoc', HistPlain('Edit', '=0', 3));
        Observer.Observe('=1|tdoc', HistPlain('Edit', '=1', 3));
        Observer.Expect('=0|tdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4,0:, ne=<>4 rows=1:R1,3:R3,0:,');
        Observer.Expect('=1|tdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4,0:, ne=<>4 rows=1:R1,3:R3,0:,');
        Observer.Verify();
    end;

    [Test]
    procedure HistFull_TenEnum_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|tdoc', HistFull('Edit', '=0', 3, false));
        Observer.Observe('=1|tdoc', HistFull('Edit', '=1', 3, false));
        Observer.Observe('=0|tdoc|set', HistFull('Edit', '=0', 3, true));
        Observer.Observe('=1|tdoc|set', HistFull('Edit', '=1', 3, true));
        Observer.Expect('=0|tdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Expect('=1|tdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Expect('=0|tdoc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Expect('=1|tdoc|set', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

    [Test]
    procedure HistFull_TenEnum_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|tdoc|view', HistFull('View', '=0', 3, false));
        Observer.Observe('=1|tdoc|view', HistFull('View', '=1', 3, false));
        Observer.Expect('=0|tdoc|view', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Expect('=1|tdoc|view', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

    [Test]
    procedure HistFullRo_EqText_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // The Full shape with CurrPage.Editable := false in OnOpenPage (the partner page sets it from a license check).
        Initialize();
        Observer.Observe('=0|doc', HistFullRo('Edit', '=0', 1, false));
        Observer.Observe('=1|doc', HistFullRo('Edit', '=1', 1, false));
        Observer.Observe('=1|doc|set', HistFullRo('Edit', '=1', 1, true));
        Observer.Observe('=1|pdoc', HistFullRo('Edit', '=1', 2, false));
        Observer.Observe('=0|tdoc', HistFullRo('Edit', '=0', 3, false));
        Observer.Observe('=1|tdoc|set', HistFullRo('Edit', '=1', 3, true));
        Observer.Expect('=0|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|doc|set', 'set=ok first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|pdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=0|tdoc', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Expect('=1|tdoc|set', 'set=ok first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

    [Test]
    procedure HistFullRo_EqText_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=0|doc|view', HistFullRo('View', '=0', 1, false));
        Observer.Observe('=1|tdoc|view', HistFullRo('View', '=1', 3, false));
        Observer.Expect('=0|doc|view', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>1 rows=1:R1,3:R3,');
        Observer.Expect('=1|tdoc|view', 'first=Yes:1 hist= eq= rows=1:R1,2:R2,3:R3,4:R4, ne=<>4 rows=1:R1,3:R3,');
        Observer.Verify();
    end;

}

// Partner search Worksheet shapes (al-runner issue 8230, from issue 6924): a Worksheet over a temporary table whose Boolean
// field has no control and whose Enum fields (Service Document Type, 4 members; Purchase Document Type, 6 members; the local
// WOE Ten Type, 10 members with Order at ordinal 4) have one; cells HistPlain/HistProps/HistCtls/HistFull/HistFullRo_* in
// codeunit 78903 above. One page per fact group:
// - WOE Hist WS Plain: the WOE Temp WS Act shape on this table;
// - WOE Hist WS Props: plus InsertAllowed = false, ModifyAllowed = true, DeleteAllowed = false, SaveValues = true, UsageCategory = Tasks;
// - WOE Hist WS Ctls: plus an editable group of controls on page variables (one with OnLookup) set with SetValue before the
//   action, a repeater with Editable = false and a field with OnDrillDown, a FactBox part with SubPageLink and two system parts;
// - WOE Hist WS Full: both, plus OnOpenPage (CurrPage.Editable := true, Rec.Reset, an IntegrationEvent publisher) and a second action;
// - WOE Hist WS Full RO: WOE Hist WS Full with CurrPage.Editable := false in OnOpenPage.
// local object: the page shapes (properties, controls, triggers, parts) and the Enum sizes are what the tests check.
table 78904 "WOE Hist Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "Service Document Type") { }
        field(3; PDocType; Enum "Purchase Document Type") { }
        field(4; IsHist; Boolean) { }
        field(5; Name; Text[30]) { }
        field(6; TType; Enum "WOE Ten Type") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    local procedure AddRow(NewId: Integer; NewType: Enum "Service Document Type"; NewPType: Enum "Purchase Document Type"; NewTType: Enum "WOE Ten Type"; NewHist: Boolean)
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.DocType := NewType;
        Rec.PDocType := NewPType;
        Rec.TType := NewTType;
        Rec.IsHist := NewHist;
        Rec.Name := 'R' + Format(NewId);
        Rec.Insert();
    end;

    procedure FourRows()
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddRow(1, "Service Document Type"::Quote, "Purchase Document Type"::Quote, "WOE Ten Type"::Quote, false);
        AddRow(2, "Service Document Type"::"Order", "Purchase Document Type"::"Order", "WOE Ten Type"::"Order", false);
        AddRow(3, "Service Document Type"::Invoice, "Purchase Document Type"::Invoice, "WOE Ten Type"::Invoice, true);
        AddRow(4, "Service Document Type"::"Order", "Purchase Document Type"::"Order", "WOE Ten Type"::"Order", true);
    end;
}

// 10 members, Order at ordinal 4: the member count and the ordinal of Order differ from both base Enums above.
enum 78904 "WOE Ten Type"
{
    Extensible = false;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Blanket Order") { Caption = 'Blanket Order'; }
    value(2; Invoice) { Caption = 'Invoice'; }
    value(3; "Credit Memo") { Caption = 'Credit Memo'; }
    value(4; "Order") { Caption = 'Order'; }
    value(5; "Return Order") { Caption = 'Return Order'; }
    value(6; Receipt) { Caption = 'Receipt'; }
    value(7; Shipment) { Caption = 'Shipment'; }
    value(8; Transfer) { Caption = 'Transfer'; }
    value(9; Archive) { Caption = 'Archive'; }
}

page 78905 "WOE Hist WS Plain"
{
    PageType = Worksheet;
    SourceTable = "WOE Hist Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WOE Hist WS Plain';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(PDocTypeCtl; Rec.PDocType) { ApplicationArea = All; }
                field(TTypeCtl; Rec.TType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 78906 "WOE Hist WS Props"
{
    PageType = Worksheet;
    SourceTable = "WOE Hist Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = Tasks;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;
    SaveValues = true;
    Caption = 'WOE Hist WS Props';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(PDocTypeCtl; Rec.PDocType) { ApplicationArea = All; }
                field(TTypeCtl; Rec.TType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 78907 "WOE Hist WS Ctls"
{
    PageType = Worksheet;
    SourceTable = "WOE Hist Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WOE Hist WS Ctls';

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Editable = true;
                field(OrderFld; DocFilter[2]) { ApplicationArea = All; Caption = 'Order'; }
                field(CustFld; CustFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Customer No.';

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        exit(false);
                    end;
                }
                field(RefFld; RefFilter) { ApplicationArea = All; Caption = 'Reference'; }
            }
            repeater(Rows)
            {
                Editable = false;
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(PDocTypeCtl; Rec.PDocType) { ApplicationArea = All; }
                field(TTypeCtl; Rec.TType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WOE Hist FactBox")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
            systempart(LinksPart; Links) { ApplicationArea = All; }
            systempart(NotesPart; Notes) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        DocFilter: array[10] of Boolean;
        CustFilter: Code[20];
        RefFilter: Text;
}

page 78908 "WOE Hist WS Full"
{
    PageType = Worksheet;
    SourceTable = "WOE Hist Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = Tasks;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;
    SaveValues = true;
    Caption = 'WOE Hist WS Full';

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Editable = true;
                field(OrderFld; DocFilter[2]) { ApplicationArea = All; Caption = 'Order'; }
                field(CustFld; CustFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Customer No.';

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        exit(false);
                    end;
                }
                field(RefFld; RefFilter) { ApplicationArea = All; Caption = 'Reference'; }
            }
            repeater(Rows)
            {
                Editable = false;
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(PDocTypeCtl; Rec.PDocType) { ApplicationArea = All; }
                field(TTypeCtl; Rec.TType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WOE Hist FactBox")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
            systempart(LinksPart; Links) { ApplicationArea = All; }
            systempart(NotesPart; Notes) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(OpenAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    var
        DocFilter: array[10] of Boolean;
        CustFilter: Code[20];
        RefFilter: Text;

    trigger OnOpenPage()
    begin
        CurrPage.Editable := true;
        ClearFilters();
    end;

    procedure ClearFilters()
    begin
        Rec.Reset();
        CustFilter := '';
        RefFilter := '';
        OnClearFilters(Rec);
    end;

    [IntegrationEvent(true, false)]
    local procedure OnClearFilters(var Line: Record "WOE Hist Line")
    begin
    end;
}

page 78909 "WOE Hist FactBox"
{
    PageType = CardPart;
    SourceTable = "WOE Hist Line";
    Caption = 'WOE Hist FactBox';

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 78917 "WOE Hist WS Full RO"
{
    PageType = Worksheet;
    SourceTable = "WOE Hist Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = Tasks;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;
    SaveValues = true;
    Caption = 'WOE Hist WS Full RO';

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Editable = true;
                field(OrderFld; DocFilter[2]) { ApplicationArea = All; Caption = 'Order'; }
                field(CustFld; CustFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Customer No.';

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        exit(false);
                    end;
                }
                field(RefFld; RefFilter) { ApplicationArea = All; Caption = 'Reference'; }
            }
            repeater(Rows)
            {
                Editable = false;
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(PDocTypeCtl; Rec.PDocType) { ApplicationArea = All; }
                field(TTypeCtl; Rec.TType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WOE Hist FactBox")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
            systempart(LinksPart; Links) { ApplicationArea = All; }
            systempart(NotesPart; Notes) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(OpenAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    var
        DocFilter: array[10] of Boolean;
        CustFilter: Code[20];
        RefFilter: Text;

    trigger OnOpenPage()
    begin
        CurrPage.Editable := false;
        ClearFilters();
    end;

    procedure ClearFilters()
    begin
        Rec.Reset();
        CustFilter := '';
        RefFilter := '';
        OnClearFilters(Rec);
    end;

    [IntegrationEvent(true, false)]
    local procedure OnClearFilters(var Line: Record "WOE Hist Line")
    begin
    end;
}
