// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud). TestPage; ModalPageHandler and PageHandler with a TestPage.
// local object: the route the page is opened by, the row triggers that change Rec during the walk, an action and a saved write before
// Fixtures used: Probe Observer (codeunit 69160); own objects 88338 to 88349
//   Last(), an editable list and a virtual table list are what is under test
// Probe (al-runner issue 6924, runner PR 10951): Last() on a list page with OnAfterGetRecord and OnAfterGetCurrRecord (log R<id>, C<id>).
//   T2: OpenView, OpenEdit, TestPage.Trap with Page.Run, a PageHandler, a ModalPageHandler, RunModal on a Page variable. T3: a row trigger that
//   assigns a field, sets a filter, calls Get, calls Next or modifies the row at row 25 of 41. T4: an action, a saved write and Next/Previous
//   before Last(). T5: a list over the virtual tables AllObjWithCaption and Field.
// Result (measured, identical on 27.5, 28.5 and 29.0): the route changes nothing. The walk runs on the page's own Rec: a filter set in
//   the trigger ends the walk at the filter, Get(35) continues after row 35, Next skips a row, a Modify is stored, a field assignment shows
//   in the page row and is not stored. An action re-reads the first window; Last() is then the known walk. On an editable list opened
//   with OpenEdit an extra OnAfterGetCurrRecord on the empty record (C0) runs before the last row is shown (see LastOnLongListEditable.al).
//   A virtual table list is walked like a table: the log of Last() has Count - 17 entries and ends with the last key.
// BC versions: 27, 28, 29

table 88338 "WC Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 88339 "WC Log"
{
    SingleInstance = true;
    var
        Text: Text;
        Entries: Integer;

    procedure Add(Entry: Text)
    begin
        if Text <> '' then
            Text += ';';
        Text += Entry;
        Entries += 1;
    end;

    procedure Take() Result: Text
    begin
        Result := Format(Entries) + ':' + Text;
        Text := '';
        Entries := 0;
    end;
}


page 88340 "WC Plain"
{
    PageType = List;
    SourceTable = "WC Row";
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

    actions
    {
        area(Processing)
        {
            action(LogAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));

    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88341 "WC Edit"
{
    PageType = List;
    SourceTable = "WC Row";
    ApplicationArea = All;
    UsageCategory = None;
    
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

    actions
    {
        area(Processing)
        {
            action(LogAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));

    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Format(Rec.Id));
        exit(true);
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88342 "WC Asg"
{
    PageType = List;
    SourceTable = "WC Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        Rec.Name += 'x';
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88343 "WC Flt"
{
    PageType = List;
    SourceTable = "WC Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        if Rec.Id = 25 then
            Rec.SetRange(Id, 1, 30);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88344 "WC Get"
{
    PageType = List;
    SourceTable = "WC Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        if Rec.Id = 25 then
            Rec.Get(35);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88345 "WC Nxt"
{
    PageType = List;
    SourceTable = "WC Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        if Rec.Id = 25 then
            Rec.Next();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88346 "WC Mod"
{
    PageType = List;
    SourceTable = "WC Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        if Rec.Id = 25 then begin
            Rec.Name := 'm';
            Rec.Modify();
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88347 "WC VT"
{
    PageType = List;
    SourceTable = AllObjWithCaption;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Object Type"; Rec."Object Type") { ApplicationArea = All; }
                field("Object ID"; Rec."Object ID") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(KeyOf()));

    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(KeyOf()));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(KeyOf()));
    end;

    local procedure KeyOf(): Text
    begin
        exit(Format(Rec."Object Type") + ' ' + Format(Rec."Object ID"));
    end;

    var
        Log: Codeunit "WC Log";
}

page 88348 "WC VT Field"
{
    PageType = List;
    SourceTable = Field;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(TableNo; Rec.TableNo) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(KeyOf()));

    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(KeyOf()));
        if Rec.GetFilters() <> '' then
            Log.Add('G' + Rec.GetFilters());
    end;

    procedure Dump(): Text
    begin
        exit(Rec.GetFilters() + '|' + Format(KeyOf()));
    end;

    local procedure KeyOf(): Text
    begin
        exit(Format(Rec.TableNo) + ' ' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "WC Log";
}

codeunit 88349 "WC T2 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "WC Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "WC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        Log.Take();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure Stored()
    var
        Row: Record "WC Row";
    begin
        Row.Get(25);
        Observer.Observe('stored25', Row.Name);
        Observer.Observe('storedCount', Format(Row.Count()));
        Row.SetFilter(Name, '<>N*');
        Observer.Observe('storedChanged', Format(Row.Count()));
    end;

    [Test]
    procedure T2_Plain_OpenView_25()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_OpenView_25).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25 N25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Plain_OpenEdit_25()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_OpenEdit_25).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(25);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25 N25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Plain_PageRunTrap_25()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_PageRunTrap_25).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(25);
        P.Trap();
        Page.Run(Page::"WC Plain");
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25 N25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerPlain')]
    procedure T2_Plain_PageRunHandler_25()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_PageRunHandler_25).
    begin
        Initialize(25);
        Page.Run(Page::"WC Plain");
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25 N25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerPlain')]
    procedure T2_Plain_RunModalHandler_25()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_RunModalHandler_25).
    begin
        Initialize(25);
        Page.RunModal(Page::"WC Plain");
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25 N25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerPlain')]
    procedure T2_Plain_RunModalVar_25()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_RunModalVar_25).
    var
        List: Page "WC Plain";
    begin
        Initialize(25);
        List.RunModal();
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25 N25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Plain_OpenView_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_OpenView_41).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Plain_OpenEdit_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_OpenEdit_41).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Plain_PageRunTrap_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_PageRunTrap_41).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(41);
        P.Trap();
        Page.Run(Page::"WC Plain");
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logClose', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerPlain')]
    procedure T2_Plain_PageRunHandler_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_PageRunHandler_41).
    begin
        Initialize(41);
        Page.Run(Page::"WC Plain");
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerPlain')]
    procedure T2_Plain_RunModalHandler_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_RunModalHandler_41).
    begin
        Initialize(41);
        Page.RunModal(Page::"WC Plain");
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerPlain')]
    procedure T2_Plain_RunModalVar_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T2_Plain_RunModalVar_41).
    var
        List: Page "WC Plain";
    begin
        Initialize(41);
        List.RunModal();
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [PageHandler]
    procedure PageHandlerPlain(var P: TestPage "WC Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
    end;

    [ModalPageHandler]
    procedure ModalHandlerPlain(var P: TestPage "WC Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
    end;

    [Test]
    procedure T3_Asg_OpenView_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Asg_OpenView_41).
    var
        P: TestPage "WC Asg";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1x');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41x');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleAsg')]
    procedure T3_Asg_LookupVar_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Asg_LookupVar_41).
    var
        List: Page "WC Asg";
        Row: Record "WC Row";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id) + ' ' + Row.Name);
        Observer.Observe('dump', List.Dump());
        Observer.Observe('logAfter', Log.Take());
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1x');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41x');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41 N41x');
        Observer.Expect('dump', '|41');
        Observer.Expect('logAfter', '0:');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleAsg(var P: TestPage "WC Asg")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    procedure T3_Flt_OpenView_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Flt_OpenView_41).
    var
        P: TestPage "WC Flt";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '30 N30');
        Observer.Expect('log', '14:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30;GId: 1..30');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleFlt')]
    procedure T3_Flt_LookupVar_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Flt_LookupVar_41).
    var
        List: Page "WC Flt";
        Row: Record "WC Row";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id) + ' ' + Row.Name);
        Observer.Observe('dump', List.Dump());
        Observer.Observe('logAfter', Log.Take());
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '30 N30');
        Observer.Expect('log', '14:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30;GId: 1..30');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '30 N30');
        Observer.Expect('dump', 'Id: 1..30|30');
        Observer.Expect('logAfter', '0:');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleFlt(var P: TestPage "WC Flt")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    procedure T3_Get_OpenView_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Get_OpenView_41).
    var
        P: TestPage "WC Get";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '14:R20;R21;R22;R23;R24;R25;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleGet')]
    procedure T3_Get_LookupVar_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Get_LookupVar_41).
    var
        List: Page "WC Get";
        Row: Record "WC Row";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id) + ' ' + Row.Name);
        Observer.Observe('dump', List.Dump());
        Observer.Observe('logAfter', Log.Take());
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '14:R20;R21;R22;R23;R24;R25;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41 N41');
        Observer.Expect('dump', '|41');
        Observer.Expect('logAfter', '0:');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleGet(var P: TestPage "WC Get")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    procedure T3_Nxt_OpenView_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Nxt_OpenView_41).
    var
        P: TestPage "WC Nxt";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '23:R20;R21;R22;R23;R24;R25;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleNxt')]
    procedure T3_Nxt_LookupVar_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Nxt_LookupVar_41).
    var
        List: Page "WC Nxt";
        Row: Record "WC Row";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id) + ' ' + Row.Name);
        Observer.Observe('dump', List.Dump());
        Observer.Observe('logAfter', Log.Take());
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '23:R20;R21;R22;R23;R24;R25;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41 N41');
        Observer.Expect('dump', '|41');
        Observer.Expect('logAfter', '0:');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleNxt(var P: TestPage "WC Nxt")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    procedure T3_Mod_OpenView_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Mod_OpenView_41).
    var
        P: TestPage "WC Mod";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('stored25', 'm');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleMod')]
    procedure T3_Mod_LookupVar_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T3_Mod_LookupVar_41).
    var
        List: Page "WC Mod";
        Row: Record "WC Row";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id) + ' ' + Row.Name);
        Observer.Observe('dump', List.Dump());
        Observer.Observe('logAfter', Log.Take());
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('row1', '1 N1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41 N41');
        Observer.Expect('dump', '|41');
        Observer.Expect('logAfter', '0:');
        Observer.Expect('stored25', 'm');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleMod(var P: TestPage "WC Mod")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('row1', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    procedure T4_Action_Last_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T4_Action_Last_41).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        P.LogAct.Invoke();
        Observer.Observe('logAct', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('logAct', '26:R1;A;R1;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Edit_SetValue_Previous_Last_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T4_Edit_SetValue_Previous_Last_41).
    var
        P: TestPage "WC Edit";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('logNext', Log.Take());
        P.Name.SetValue('x2');
        Observer.Observe('logSet', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Observe('logClose', Log.Take());
        Stored();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('logNext', '3:R2;R2;C2');
        Observer.Expect('logSet', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '4:M2;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('logClose', '0:');
        Observer.Expect('stored25', 'N25');
        Observer.Expect('storedCount', '41');
        Observer.Expect('storedChanged', '1');
        Observer.Verify();
    end;

    [Test]
    procedure T4_NextPrevious_Last_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T4_NextPrevious_Last_41).
    var
        P: TestPage "WC Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logMove', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logMove', '6:R2;R2;C2;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Edit_NextPrevious_Last_41()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T4_Edit_NextPrevious_Last_41).
    var
        P: TestPage "WC Edit";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logMove', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value() + ' ' + P.Name.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logMove', '6:R2;R2;C2;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41 N41');
        Observer.Expect('log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Verify();
    end;

    local procedure Entries(LogText: Text): Integer
    var
        N: Integer;
    begin
        Evaluate(N, CopyStr(LogText, 1, StrPos(LogText, ':') - 1));
        exit(N);
    end;

    [Test]
    procedure T5_VT_OpenView_Last()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T5_VT_OpenView_Last).
    var
        P: TestPage "WC VT";
        Rec: Record AllObjWithCaption;
        OpenLog: Text;
        LastLog: Text;
    begin
        Log.Take();
        P.OpenView();
        OpenLog := Log.Take();
        Observer.Observe('openEntries', Format(Entries(OpenLog)));
        Observer.Observe('last', Format(P.Last()));
        LastLog := Log.Take();
        Rec.FindLast();
        Observer.Observe('entriesVsCount', Format(Entries(LastLog) - Rec.Count()));
        Observer.Observe('endsWithLastKey', Format(LastLog.EndsWith('C' + Format(Rec."Object Type") + ' ' + Format(Rec."Object ID"))));
        P.Close();
        Observer.Expect('openEntries', '23');
        Observer.Expect('last', 'Yes');
        Observer.Expect('entriesVsCount', '-17');
        Observer.Expect('endsWithLastKey', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure T5_VTField_OpenView_Last()
    // CLAIM: Rows walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell T5_VTField_OpenView_Last).
    var
        P: TestPage "WC VT Field";
        Rec: Record Field;
        OpenLog: Text;
        LastLog: Text;
    begin
        Log.Take();
        P.OpenView();
        OpenLog := Log.Take();
        Observer.Observe('openEntries', Format(Entries(OpenLog)));
        Observer.Observe('last', Format(P.Last()));
        LastLog := Log.Take();
        Rec.FindLast();
        Observer.Observe('entriesVsCount', Format(Entries(LastLog) - Rec.Count()));
        Observer.Observe('endsWithLastKey', Format(LastLog.EndsWith('C' + Format(Rec.TableNo) + ' ' + Format(Rec."No."))));
        P.Close();
        Observer.Expect('openEntries', '23');
        Observer.Expect('last', 'Yes');
        Observer.Expect('entriesVsCount', '-17');
        Observer.Expect('endsWithLastKey', 'Yes');
        Observer.Verify();
    end;
}
