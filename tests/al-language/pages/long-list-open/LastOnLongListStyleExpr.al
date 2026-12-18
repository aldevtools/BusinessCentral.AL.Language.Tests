// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud). TestPage; ModalPageHandler and PageHandler with a TestPage.
// local object: the column properties StyleExpr, Visible and Editable (set from variables) and the row count are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own objects 63320 to 63327
// Probe (al-runner issue 6924, runner PR 10951): a list page whose OnAfterGetRecord sets a style text and two flags; one page each with
//   no column property, StyleExpr, Visible, Editable (plain), and a find page with StyleExpr. 20 to 100 rows, OpenView or lookup variable.
//   Log: R<id> OnAfterGetRecord, S<id> the procedure that sets the variables, C<id> OnAfterGetCurrRecord, N and F of the find page.
// Result (measured, identical on 27.5, 28.5 and 29.0): Visible and Editable change nothing (open 45 entries, Last the known walk from row
//   20). A column with StyleExpr makes the open read two windows (rows 1 to 20, then rows 20 to 40) and go back to row 1: the client holds
//   40 rows. Last() then starts at row 40 (the last row read), or at the shown row when the list has no more than 40 rows.
// BC versions: 27, 28, 29

table 63320 "WB Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63321 "WB Log"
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


page 63323 "WB P Style"
{
    PageType = List;
    SourceTable = "WB Row";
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
                field(Name; Rec.Name) { ApplicationArea = All; StyleExpr = StyleTxt; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        SetFlags();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure SetFlags()
    begin
        Log.Add('S' + Format(Rec.Id));
        StyleTxt := 'Standard';
        VisFlag := Rec.Id <> 3;
        EdFlag := Rec.Id mod 2 = 0;
    end;

    var
        Log: Codeunit "WB Log";
        StyleTxt: Text;
        VisFlag: Boolean;
        EdFlag: Boolean;
}

page 63327 "WB P StyleFind"
{
    PageType = List;
    SourceTable = "WB Row";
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
                field(Name; Rec.Name) { ApplicationArea = All; StyleExpr = StyleTxt; }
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
        SetFlags();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure SetFlags()
    begin
        Log.Add('S' + Format(Rec.Id));
        StyleTxt := 'Standard';
        VisFlag := Rec.Id <> 3;
        EdFlag := Rec.Id mod 2 = 0;
    end;

    var
        Log: Codeunit "WB Log";
        StyleTxt: Text;
        VisFlag: Boolean;
        EdFlag: Boolean;
}


page 63322 "WB P None"
{
    PageType = List;
    SourceTable = "WB Row";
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
                field(Name; Rec.Name) { ApplicationArea = All;  }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        SetFlags();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure SetFlags()
    begin
        Log.Add('S' + Format(Rec.Id));
        StyleTxt := 'Standard';
        VisFlag := Rec.Id <> 3;
        EdFlag := Rec.Id mod 2 = 0;
    end;

    var
        Log: Codeunit "WB Log";
        StyleTxt: Text;
        VisFlag: Boolean;
        EdFlag: Boolean;
}

page 63324 "WB P Vis"
{
    PageType = List;
    SourceTable = "WB Row";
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
                field(Name; Rec.Name) { ApplicationArea = All; Visible = VisFlag; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        SetFlags();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure SetFlags()
    begin
        Log.Add('S' + Format(Rec.Id));
        StyleTxt := 'Standard';
        VisFlag := Rec.Id <> 3;
        EdFlag := Rec.Id mod 2 = 0;
    end;

    var
        Log: Codeunit "WB Log";
        StyleTxt: Text;
        VisFlag: Boolean;
        EdFlag: Boolean;
}

page 63326 "WB P Ed"
{
    PageType = List;
    SourceTable = "WB Row";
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
                field(Name; Rec.Name) { ApplicationArea = All; Editable = EdFlag; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        SetFlags();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure SetFlags()
    begin
        Log.Add('S' + Format(Rec.Id));
        StyleTxt := 'Standard';
        VisFlag := Rec.Id <> 3;
        EdFlag := Rec.Id mod 2 = 0;
    end;

    var
        Log: Codeunit "WB Log";
        StyleTxt: Text;
        VisFlag: Boolean;
        EdFlag: Boolean;
}


codeunit 63325 "WB T1C Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "WB Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "WB Row";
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
    procedure P_Style_OpenView_20()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Style_OpenView_20).
    var
        P: TestPage "WB P Style";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '20');
        Observer.Expect('log', '5:R20;S20;R20;S20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure P_Style_OpenView_21()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Style_OpenView_21).
    var
        P: TestPage "WB P Style";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '51:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '21');
        Observer.Expect('log', '5:R21;S21;R21;S21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure P_Style_OpenView_40()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Style_OpenView_40).
    var
        P: TestPage "WB P Style";
    begin
        Initialize(40);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '89:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '40');
        Observer.Expect('log', '7:R40;S40;R40;S40;R40;S40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure P_Style_OpenView_60()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Style_OpenView_60).
    var
        P: TestPage "WB P Style";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '89:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '60');
        Observer.Expect('log', '45:R40;S40;R41;S41;R42;S42;R43;S43;R44;S44;R45;S45;R46;S46;R47;S47;R48;S48;R49;S49;R50;S50;R51;S51;R52;S52;R53;S53;R54;S54;R55;S55;R56;S56;R57;S57;R58;S58;R59;S59;R60;S60;R60;S60;C60');
        Observer.Verify();
    end;

    [Test]
    procedure P_Style_OpenView_61()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Style_OpenView_61).
    var
        P: TestPage "WB P Style";
    begin
        Initialize(61);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '89:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '47:R40;S40;R41;S41;R42;S42;R43;S43;R44;S44;R45;S45;R46;S46;R47;S47;R48;S48;R49;S49;R50;S50;R51;S51;R52;S52;R53;S53;R54;S54;R55;S55;R56;S56;R57;S57;R58;S58;R59;S59;R60;S60;R61;S61;R61;S61;C61');
        Observer.Verify();
    end;

    [Test]
    procedure P_Style_OpenView_100()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Style_OpenView_100).
    var
        P: TestPage "WB P Style";
    begin
        Initialize(100);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '89:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '100');
        Observer.Expect('log', '125:R40;S40;R41;S41;R42;S42;R43;S43;R44;S44;R45;S45;R46;S46;R47;S47;R48;S48;R49;S49;R50;S50;R51;S51;R52;S52;R53;S53;R54;S54;R55;S55;R56;S56;R57;S57;R58;S58;R59;S59;R60;S60;R61;S61;R62;S62;R63;S63;R64;S64;R65;S65;R66;S66;R67;S67;R68;S68;R69;S69;R70;S70;R71;S71;R72;S72;R73;S73;R74;S74;R75;S75;R76;S76;R77;S77;R78;S78;R79;S79;R80;S80;R81;S81;R82;S82;R83;S83;R84;S84;R85;S85;R86;S86;R87;S87;R88;S88;R89;S89;R90;S90;R91;S91;R92;S92;R93;S93;R94;S94;R95;S95;R96;S96;R97;S97;R98;S98;R99;S99;R100;S100;R100;S100;C100');
        Observer.Verify();
    end;

    [Test]
    procedure P_StyleFind_OpenView_41()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_StyleFind_OpenView_41).
    var
        P: TestPage "WB P StyleFind";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '131:F(=><)=Yes;R1;S1;N(1)=1;R2;S2;N(1)=1;R3;S3;N(1)=1;R4;S4;N(1)=1;R5;S5;N(1)=1;R6;S6;N(1)=1;R7;S7;N(1)=1;R8;S8;N(1)=1;R9;S9;N(1)=1;R10;S10;N(1)=1;R11;S11;N(1)=1;R12;S12;N(1)=1;R13;S13;N(1)=1;R14;S14;N(1)=1;R15;S15;N(1)=1;R16;S16;N(1)=1;R17;S17;N(1)=1;R18;S18;N(1)=1;R19;S19;N(1)=1;R20;S20;R1;S1;N(-1)=0;R20;S20;N(1)=1;R21;S21;N(1)=1;R22;S22;N(1)=1;R23;S23;N(1)=1;R24;S24;N(1)=1;R25;S25;N(1)=1;R26;S26;N(1)=1;R27;S27;N(1)=1;R28;S28;N(1)=1;R29;S29;N(1)=1;R30;S30;N(1)=1;R31;S31;N(1)=1;R32;S32;N(1)=1;R33;S33;N(1)=1;R34;S34;N(1)=1;R35;S35;N(1)=1;R36;S36;N(1)=1;R37;S37;N(1)=1;R38;S38;N(1)=1;R39;S39;N(1)=1;R40;S40;R1;S1;F(=)=Yes;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '10:R40;S40;N(1)=1;R41;S41;N(1)=0;F(=)=Yes;R41;S41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure P_StyleFind_OpenView_61()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_StyleFind_OpenView_61).
    var
        P: TestPage "WB P StyleFind";
    begin
        Initialize(61);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '131:F(=><)=Yes;R1;S1;N(1)=1;R2;S2;N(1)=1;R3;S3;N(1)=1;R4;S4;N(1)=1;R5;S5;N(1)=1;R6;S6;N(1)=1;R7;S7;N(1)=1;R8;S8;N(1)=1;R9;S9;N(1)=1;R10;S10;N(1)=1;R11;S11;N(1)=1;R12;S12;N(1)=1;R13;S13;N(1)=1;R14;S14;N(1)=1;R15;S15;N(1)=1;R16;S16;N(1)=1;R17;S17;N(1)=1;R18;S18;N(1)=1;R19;S19;N(1)=1;R20;S20;R1;S1;N(-1)=0;R20;S20;N(1)=1;R21;S21;N(1)=1;R22;S22;N(1)=1;R23;S23;N(1)=1;R24;S24;N(1)=1;R25;S25;N(1)=1;R26;S26;N(1)=1;R27;S27;N(1)=1;R28;S28;N(1)=1;R29;S29;N(1)=1;R30;S30;N(1)=1;R31;S31;N(1)=1;R32;S32;N(1)=1;R33;S33;N(1)=1;R34;S34;N(1)=1;R35;S35;N(1)=1;R36;S36;N(1)=1;R37;S37;N(1)=1;R38;S38;N(1)=1;R39;S39;N(1)=1;R40;S40;R1;S1;F(=)=Yes;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '70:R40;S40;N(1)=1;R41;S41;N(1)=1;R42;S42;N(1)=1;R43;S43;N(1)=1;R44;S44;N(1)=1;R45;S45;N(1)=1;R46;S46;N(1)=1;R47;S47;N(1)=1;R48;S48;N(1)=1;R49;S49;N(1)=1;R50;S50;N(1)=1;R51;S51;N(1)=1;R52;S52;N(1)=1;R53;S53;N(1)=1;R54;S54;N(1)=1;R55;S55;N(1)=1;R56;S56;N(1)=1;R57;S57;N(1)=1;R58;S58;N(1)=1;R59;S59;N(1)=1;R60;S60;N(1)=1;R61;S61;N(1)=0;F(=)=Yes;R61;S61;C61');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleStyle')]
    procedure P_Style_LookupVar_61()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Style_LookupVar_61).
    var
        List: Page "WB P Style";
        Action: Action;
    begin
        Initialize(61);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '89:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '47:R40;S40;R41;S41;R42;S42;R43;S43;R44;S44;R45;S45;R46;S46;R47;S47;R48;S48;R49;S49;R50;S50;R51;S51;R52;S52;R53;S53;R54;S54;R55;S55;R56;S56;R57;S57;R58;S58;R59;S59;R60;S60;R61;S61;R61;S61;C61');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleStyle(var P: TestPage "WB P Style")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [Test]
    procedure P_None_OpenView_25()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_None_OpenView_25).
    var
        P: TestPage "WB P None";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '15:R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R25;S25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure P_None_OpenView_41()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_None_OpenView_41).
    var
        P: TestPage "WB P None";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47:R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R41;S41;R41;S41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure P_Vis_OpenView_25()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Vis_OpenView_25).
    var
        P: TestPage "WB P Vis";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '15:R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R25;S25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure P_Vis_OpenView_41()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Vis_OpenView_41).
    var
        P: TestPage "WB P Vis";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47:R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R41;S41;R41;S41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure P_Ed_OpenView_25()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Ed_OpenView_25).
    var
        P: TestPage "WB P Ed";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '15:R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R25;S25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure P_Ed_OpenView_41()
    // CLAIM: Style walk: the log of the open, the result and the row of Last(), the log of Last() and the values after it are the ones asserted below (cell P_Ed_OpenView_41).
    var
        P: TestPage "WB P Ed";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47:R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R41;S41;R41;S41;C41');
        Observer.Verify();
    end;
}
