// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud). TestPage; ModalPageHandler and PageHandler with a TestPage.
// local object: an editable list (the empty insert row at the end), InsertAllowed, DelayedInsert, ModifyAllowed, DeleteAllowed are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own objects 63345 to 63354
// Probe (al-runner issue 6924, runner PR 10951): Last() on an editable list page opened with OpenEdit (row counts 15 to 61), OpenView, a
//   lookup variable; a find page; pages with InsertAllowed false, DelayedInsert, ModifyAllowed false, DeleteAllowed false; a page with
//   Editable false opened with OpenEdit. Log: R<id>, C<id> (C0 is the empty record), N and F on the find page.
// Result (measured, identical on 27.5, 28.5 and 29.0): on an editable list opened with OpenEdit, Last() runs OnAfterGetCurrRecord of the
//   empty record (C0) after the walk and before the last row is shown: R20..R<last>;C0;R<last>;R<last>;C<last>. With 20 rows or fewer
//   the log is C0;R<last>;R<last>;C<last>. InsertAllowed = false removes C0; DelayedInsert, ModifyAllowed = false, DeleteAllowed = false
//   keep it. OpenView, a lookup variable and Editable = false give the known walk without C0.
// BC versions: 27, 28, 29

table 63345 "WD Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63346 "WD Log"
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


page 63347 "WD E Plain"
{
    PageType = List;
    SourceTable = "WD Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WD Log";
}

page 63348 "WD E Find"
{
    PageType = List;
    SourceTable = "WD Row";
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
        Log: Codeunit "WD Log";
}

page 63349 "WD E NoIns"
{
    PageType = List;
    SourceTable = "WD Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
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
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WD Log";
}

page 63350 "WD E Delay"
{
    PageType = List;
    SourceTable = "WD Row";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;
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
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WD Log";
}

page 63351 "WD E NoMod"
{
    PageType = List;
    SourceTable = "WD Row";
    ApplicationArea = All;
    UsageCategory = None;
    ModifyAllowed = false;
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
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WD Log";
}

page 63352 "WD E NoDel"
{
    PageType = List;
    SourceTable = "WD Row";
    ApplicationArea = All;
    UsageCategory = None;
    DeleteAllowed = false;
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
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WD Log";
}

page 63353 "WD N Plain"
{
    PageType = List;
    SourceTable = "WD Row";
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
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WD Log";
}

codeunit 63354 "WD T3 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "WD Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "WD Row";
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

    [Test]
    procedure EPlain_OpenEdit_15()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenEdit_15).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(15);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '18:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '15');
        Observer.Expect('log', '4:C0;R15;R15;C15');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R14;R14;C14');
        Observer.Verify();
    end;

    [Test]
    procedure EPlain_OpenEdit_20()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenEdit_20).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(20);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '20');
        Observer.Expect('log', '4:C0;R20;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure EPlain_OpenEdit_21()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenEdit_21).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '21');
        Observer.Expect('log', '6:R20;R21;C0;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure EPlain_OpenEdit_25()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenEdit_25).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(25);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '10:R20;R21;R22;R23;R24;R25;C0;R25;R25;C25');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R24;R24;C24');
        Observer.Verify();
    end;

    [Test]
    procedure EPlain_OpenEdit_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenEdit_41).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure EPlain_OpenEdit_61()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenEdit_61).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(61);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '46:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R61;C0;R61;R61;C61');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R60;R60;C60');
        Observer.Verify();
    end;

    [Test]
    procedure EPlain_OpenView_25()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenView_25).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R24;R24;C24');
        Observer.Verify();
    end;

    [Test]
    procedure EPlain_OpenView_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_OpenView_41).
    var
        P: TestPage "WD E Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure EFind_OpenEdit_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EFind_OpenEdit_41).
    var
        P: TestPage "WD E Find";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '49:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;C0;R41;F(=)=Yes;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '4:R40;F(=)=Yes;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure EFind_OpenEdit_25()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EFind_OpenEdit_25).
    var
        P: TestPage "WD E Find";
    begin
        Initialize(25);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '17:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=0;C0;R25;F(=)=Yes;R25;C25');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '4:R24;F(=)=Yes;R24;C24');
        Observer.Verify();
    end;

    [Test]
    procedure ENoIns_OpenEdit_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell ENoIns_OpenEdit_41).
    var
        P: TestPage "WD E NoIns";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure EDelay_OpenEdit_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EDelay_OpenEdit_41).
    var
        P: TestPage "WD E Delay";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure ENoMod_OpenEdit_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell ENoMod_OpenEdit_41).
    var
        P: TestPage "WD E NoMod";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure ENoDel_OpenEdit_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell ENoDel_OpenEdit_41).
    var
        P: TestPage "WD E NoDel";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure NPlain_OpenEdit_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell NPlain_OpenEdit_41).
    var
        P: TestPage "WD N Plain";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleEPlain')]
    procedure EPlain_LookupVar_41()
    // CLAIM: Edit walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell EPlain_LookupVar_41).
    var
        List: Page "WD E Plain";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleEPlain(var P: TestPage "WD E Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;
}
