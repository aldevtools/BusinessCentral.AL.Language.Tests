// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: two and three page extensions of one app, each with a function column and OnAfterGetRecord (ids 85550-85559)
// Fixtures used: Probe Observer (codeunit 69160); own objects as listed (table 85550 "LOF Row" is declared here and used by the other LongOpen* files of this folder)
// Probe (al-runtime-rs issue 6924 / PR 10984 review round 1): Last() after OpenView / OpenEdit / lookup variable. Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, F/X function column, E extension row trigger, F(..)/N(..) find triggers.
// Result (27.5, 28.5 and 29.0, identical): row trigger R, then each extension's OnAfterGetRecord in id order (EA;EB;EC), column functions in column order = reverse of extension order (XC;XB;XA). All tests of this file use 21 rows. The ids of the extensions rise in the order of the declarations in this file, so id order and declaration order are not told apart; name order is excluded (the names run against the ids).
// CLAIM: After the row trigger each page extension's OnAfterGetRecord runs in the order of declaration, which here is also id order (the two are not told apart); the column functions run in column order, the reverse of the extension order.
// BC versions: 27, 28, 29

table 85550 "LOF Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 85551 "LOF Ext Log"
{
    SingleInstance = true;
    var
        Text: Text;
        Entries: Integer;
        Cfg: Integer;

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

    procedure SetCfg(Value: Integer)
    begin
        Cfg := Value;
    end;

    procedure GetCfg(): Integer
    begin
        exit(Cfg);
    end;
}

page 85552 "LOF Ext Base2"
{
    PageType = List;
    SourceTable = "LOF Row";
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

    var
        Log: Codeunit "LOF Ext Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

page 85553 "LOF Ext Base3"
{
    PageType = List;
    SourceTable = "LOF Row";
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

    var
        Log: Codeunit "LOF Ext Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

pageextension 85554 "LOF E2 Zed" extends "LOF Ext Base2"
{
    layout
    {
        addafter(Name)
        {
            field(ColA; FnA()) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('EA' + Format(Rec.Id));
    end;

    local procedure FnA(): Text
    begin
        Log.Add('XA' + Format(Rec.Id));
        exit('xA' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LOF Ext Log";
}

pageextension 85555 "LOF E2 Ant" extends "LOF Ext Base2"
{
    layout
    {
        addafter(Name)
        {
            field(ColB; FnB()) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('EB' + Format(Rec.Id));
    end;

    local procedure FnB(): Text
    begin
        Log.Add('XB' + Format(Rec.Id));
        exit('xB' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LOF Ext Log";
}

pageextension 85556 "LOF E3 Zed" extends "LOF Ext Base3"
{
    layout
    {
        addafter(Name)
        {
            field(ColA; FnA()) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('EA' + Format(Rec.Id));
    end;

    local procedure FnA(): Text
    begin
        Log.Add('XA' + Format(Rec.Id));
        exit('xA' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LOF Ext Log";
}

pageextension 85557 "LOF E3 Mid" extends "LOF Ext Base3"
{
    layout
    {
        addafter(Name)
        {
            field(ColB; FnB()) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('EB' + Format(Rec.Id));
    end;

    local procedure FnB(): Text
    begin
        Log.Add('XB' + Format(Rec.Id));
        exit('xB' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LOF Ext Log";
}

pageextension 85558 "LOF E3 Ant" extends "LOF Ext Base3"
{
    layout
    {
        addafter(Name)
        {
            field(ColC; FnC()) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('EC' + Format(Rec.Id));
    end;

    local procedure FnC(): Text
    begin
        Log.Add('XC' + Format(Rec.Id));
        exit('xC' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LOF Ext Log";
}

codeunit 85559 "LOF Ext Tests"
{
    Subtype = Test;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LOF Ext Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LOF Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        Log.SetCfg(0);
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;


    [Test]
    procedure Ext2SameApp_OpenView_20Rows_Last()
    var
        P: TestPage "LOF Ext Base2";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColA', P.ColA.Value());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;EA1;EB1;XB1;XA1;R2;EA2;EB2;XB2;XA2;R3;EA3;EB3;XB3;XA3;R4;EA4;EB4;XB4;XA4;R5;EA5;EB5;XB5;XA5;R6;EA6;EB6;XB6;XA6;R7;EA7;EB7;XB7;XA7;R8;EA8;EB8;XB8;XA8;R9;EA9;EB9;XB9;XA9;R10;EA10;EB10;XB10;XA10;R11;EA11;EB11;XB11;XA11;R12;EA12;EB12;XB12;XA12;R13;EA13;EB13;XB13;XA13;R14;EA14;EB14;XB14;XA14;R15;EA15;EB15;XB15;XA15;R16;EA16;EB16;XB16;XA16;R17;EA17;EB17;XB17;XA17;R18;EA18;EB18;XB18;XA18;R19;EA19;EB19;XB19;XA19;R20;EA20;EB20;XB20;XA20;R1;EA1;EB1;R1;EA1;EB1;XB1;XA1;C1;XB1;XA1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '11:R20;EA20;EB20;R20;EA20;EB20;XB20;XA20;C20;XB20;XA20');
        Observer.Expect('colColA', 'xA20');
        Observer.Expect('colColB', 'xB20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '11:R19;EA19;EB19;R19;EA19;EB19;XB19;XA19;C19;XB19;XA19');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2SameApp_OpenView_21Rows_Last()
    var
        P: TestPage "LOF Ext Base2";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColA', P.ColA.Value());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;EA1;EB1;XB1;XA1;R2;EA2;EB2;XB2;XA2;R3;EA3;EB3;XB3;XA3;R4;EA4;EB4;XB4;XA4;R5;EA5;EB5;XB5;XA5;R6;EA6;EB6;XB6;XA6;R7;EA7;EB7;XB7;XA7;R8;EA8;EB8;XB8;XA8;R9;EA9;EB9;XB9;XA9;R10;EA10;EB10;XB10;XA10;R11;EA11;EB11;XB11;XA11;R12;EA12;EB12;XB12;XA12;R13;EA13;EB13;XB13;XA13;R14;EA14;EB14;XB14;XA14;R15;EA15;EB15;XB15;XA15;R16;EA16;EB16;XB16;XA16;R17;EA17;EB17;XB17;XA17;R18;EA18;EB18;XB18;XA18;R19;EA19;EB19;XB19;XA19;R20;EA20;EB20;XB20;XA20;R1;EA1;EB1;R1;EA1;EB1;XB1;XA1;C1;XB1;XA1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '16:R20;EA20;EB20;R21;EA21;EB21;XB21;XA21;R21;EA21;EB21;XB21;XA21;C21;XB21;XA21');
        Observer.Expect('colColA', 'xA21');
        Observer.Expect('colColB', 'xB21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '11:R20;EA20;EB20;R20;EA20;EB20;XB20;XA20;C20;XB20;XA20');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2SameApp_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Ext Base2";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColA', P.ColA.Value());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;EA1;EB1;XB1;XA1;R2;EA2;EB2;XB2;XA2;R3;EA3;EB3;XB3;XA3;R4;EA4;EB4;XB4;XA4;R5;EA5;EB5;XB5;XA5;R6;EA6;EB6;XB6;XA6;R7;EA7;EB7;XB7;XA7;R8;EA8;EB8;XB8;XA8;R9;EA9;EB9;XB9;XA9;R10;EA10;EB10;XB10;XA10;R11;EA11;EB11;XB11;XA11;R12;EA12;EB12;XB12;XA12;R13;EA13;EB13;XB13;XA13;R14;EA14;EB14;XB14;XA14;R15;EA15;EB15;XB15;XA15;R16;EA16;EB16;XB16;XA16;R17;EA17;EB17;XB17;XA17;R18;EA18;EB18;XB18;XA18;R19;EA19;EB19;XB19;XA19;R20;EA20;EB20;XB20;XA20;R1;EA1;EB1;R1;EA1;EB1;XB1;XA1;C1;XB1;XA1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '116:R20;EA20;EB20;R21;EA21;EB21;XB21;XA21;R22;EA22;EB22;XB22;XA22;R23;EA23;EB23;XB23;XA23;R24;EA24;EB24;XB24;XA24;R25;EA25;EB25;XB25;XA25;R26;EA26;EB26;XB26;XA26;R27;EA27;EB27;XB27;XA27;R28;EA28;EB28;XB28;XA28;R29;EA29;EB29;XB29;XA29;R30;EA30;EB30;XB30;XA30;R31;EA31;EB31;XB31;XA31;R32;EA32;EB32;XB32;XA32;R33;EA33;EB33;XB33;XA33;R34;EA34;EB34;XB34;XA34;R35;EA35;EB35;XB35;XA35;R36;EA36;EB36;XB36;XA36;R37;EA37;EB37;XB37;XA37;R38;EA38;EB38;XB38;XA38;R39;EA39;EB39;XB39;XA39;R40;EA40;EB40;XB40;XA40;R41;EA41;EB41;XB41;XA41;R41;EA41;EB41;XB41;XA41;C41;XB41;XA41');
        Observer.Expect('colColA', 'xA41');
        Observer.Expect('colColB', 'xB41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '11:R40;EA40;EB40;R40;EA40;EB40;XB40;XA40;C40;XB40;XA40');
        Observer.Verify();
    end;

    [Test]
    procedure Ext3SameApp_OpenView_20Rows_Last()
    var
        P: TestPage "LOF Ext Base3";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColA', P.ColA.Value());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('colColC', P.ColC.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '155:R1;EA1;EB1;EC1;XC1;XB1;XA1;R2;EA2;EB2;EC2;XC2;XB2;XA2;R3;EA3;EB3;EC3;XC3;XB3;XA3;R4;EA4;EB4;EC4;XC4;XB4;XA4;R5;EA5;EB5;EC5;XC5;XB5;XA5;R6;EA6;EB6;EC6;XC6;XB6;XA6;R7;EA7;EB7;EC7;XC7;XB7;XA7;R8;EA8;EB8;EC8;XC8;XB8;XA8;R9;EA9;EB9;EC9;XC9;XB9;XA9;R10;EA10;EB10;EC10;XC10;XB10;XA10;R11;EA11;EB11;EC11;XC11;XB11;XA11;R12;EA12;EB12;EC12;XC12;XB12;XA12;R13;EA13;EB13;EC13;XC13;XB13;XA13;R14;EA14;EB14;EC14;XC14;XB14;XA14;R15;EA15;EB15;EC15;XC15;XB15;XA15;R16;EA16;EB16;EC16;XC16;XB16;XA16;R17;EA17;EB17;EC17;XC17;XB17;XA17;R18;EA18;EB18;EC18;XC18;XB18;XA18;R19;EA19;EB19;EC19;XC19;XB19;XA19;R20;EA20;EB20;EC20;XC20;XB20;XA20;R1;EA1;EB1;EC1;R1;EA1;EB1;EC1;XC1;XB1;XA1;C1;XC1;XB1;XA1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '15:R20;EA20;EB20;EC20;R20;EA20;EB20;EC20;XC20;XB20;XA20;C20;XC20;XB20;XA20');
        Observer.Expect('colColA', 'xA20');
        Observer.Expect('colColB', 'xB20');
        Observer.Expect('colColC', 'xC20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '15:R19;EA19;EB19;EC19;R19;EA19;EB19;EC19;XC19;XB19;XA19;C19;XC19;XB19;XA19');
        Observer.Verify();
    end;

    [Test]
    procedure Ext3SameApp_OpenView_21Rows_Last()
    var
        P: TestPage "LOF Ext Base3";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColA', P.ColA.Value());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('colColC', P.ColC.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '155:R1;EA1;EB1;EC1;XC1;XB1;XA1;R2;EA2;EB2;EC2;XC2;XB2;XA2;R3;EA3;EB3;EC3;XC3;XB3;XA3;R4;EA4;EB4;EC4;XC4;XB4;XA4;R5;EA5;EB5;EC5;XC5;XB5;XA5;R6;EA6;EB6;EC6;XC6;XB6;XA6;R7;EA7;EB7;EC7;XC7;XB7;XA7;R8;EA8;EB8;EC8;XC8;XB8;XA8;R9;EA9;EB9;EC9;XC9;XB9;XA9;R10;EA10;EB10;EC10;XC10;XB10;XA10;R11;EA11;EB11;EC11;XC11;XB11;XA11;R12;EA12;EB12;EC12;XC12;XB12;XA12;R13;EA13;EB13;EC13;XC13;XB13;XA13;R14;EA14;EB14;EC14;XC14;XB14;XA14;R15;EA15;EB15;EC15;XC15;XB15;XA15;R16;EA16;EB16;EC16;XC16;XB16;XA16;R17;EA17;EB17;EC17;XC17;XB17;XA17;R18;EA18;EB18;EC18;XC18;XB18;XA18;R19;EA19;EB19;EC19;XC19;XB19;XA19;R20;EA20;EB20;EC20;XC20;XB20;XA20;R1;EA1;EB1;EC1;R1;EA1;EB1;EC1;XC1;XB1;XA1;C1;XC1;XB1;XA1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '22:R20;EA20;EB20;EC20;R21;EA21;EB21;EC21;XC21;XB21;XA21;R21;EA21;EB21;EC21;XC21;XB21;XA21;C21;XC21;XB21;XA21');
        Observer.Expect('colColA', 'xA21');
        Observer.Expect('colColB', 'xB21');
        Observer.Expect('colColC', 'xC21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '15:R20;EA20;EB20;EC20;R20;EA20;EB20;EC20;XC20;XB20;XA20;C20;XC20;XB20;XA20');
        Observer.Verify();
    end;

    [Test]
    procedure Ext3SameApp_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Ext Base3";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColA', P.ColA.Value());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('colColC', P.ColC.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '155:R1;EA1;EB1;EC1;XC1;XB1;XA1;R2;EA2;EB2;EC2;XC2;XB2;XA2;R3;EA3;EB3;EC3;XC3;XB3;XA3;R4;EA4;EB4;EC4;XC4;XB4;XA4;R5;EA5;EB5;EC5;XC5;XB5;XA5;R6;EA6;EB6;EC6;XC6;XB6;XA6;R7;EA7;EB7;EC7;XC7;XB7;XA7;R8;EA8;EB8;EC8;XC8;XB8;XA8;R9;EA9;EB9;EC9;XC9;XB9;XA9;R10;EA10;EB10;EC10;XC10;XB10;XA10;R11;EA11;EB11;EC11;XC11;XB11;XA11;R12;EA12;EB12;EC12;XC12;XB12;XA12;R13;EA13;EB13;EC13;XC13;XB13;XA13;R14;EA14;EB14;EC14;XC14;XB14;XA14;R15;EA15;EB15;EC15;XC15;XB15;XA15;R16;EA16;EB16;EC16;XC16;XB16;XA16;R17;EA17;EB17;EC17;XC17;XB17;XA17;R18;EA18;EB18;EC18;XC18;XB18;XA18;R19;EA19;EB19;EC19;XC19;XB19;XA19;R20;EA20;EB20;EC20;XC20;XB20;XA20;R1;EA1;EB1;EC1;R1;EA1;EB1;EC1;XC1;XB1;XA1;C1;XC1;XB1;XA1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '162:R20;EA20;EB20;EC20;R21;EA21;EB21;EC21;XC21;XB21;XA21;R22;EA22;EB22;EC22;XC22;XB22;XA22;R23;EA23;EB23;EC23;XC23;XB23;XA23;R24;EA24;EB24;EC24;XC24;XB24;XA24;R25;EA25;EB25;EC25;XC25;XB25;XA25;R26;EA26;EB26;EC26;XC26;XB26;XA26;R27;EA27;EB27;EC27;XC27;XB27;XA27;R28;EA28;EB28;EC28;XC28;XB28;XA28;R29;EA29;EB29;EC29;XC29;XB29;XA29;R30;EA30;EB30;EC30;XC30;XB30;XA30;R31;EA31;EB31;EC31;XC31;XB31;XA31;R32;EA32;EB32;EC32;XC32;XB32;XA32;R33;EA33;EB33;EC33;XC33;XB33;XA33;R34;EA34;EB34;EC34;XC34;XB34;XA34;R35;EA35;EB35;EC35;XC35;XB35;XA35;R36;EA36;EB36;EC36;XC36;XB36;XA36;R37;EA37;EB37;EC37;XC37;XB37;XA37;R38;EA38;EB38;EC38;XC38;XB38;XA38;R39;EA39;EB39;EC39;XC39;XB39;XA39;R40;EA40;EB40;EC40;XC40;XB40;XA40;R41;EA41;EB41;EC41;XC41;XB41;XA41;R41;EA41;EB41;EC41;XC41;XB41;XA41;C41;XC41;XB41;XA41');
        Observer.Expect('colColA', 'xA41');
        Observer.Expect('colColB', 'xB41');
        Observer.Expect('colColC', 'xC41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '15:R40;EA40;EB40;EC40;R40;EA40;EB40;EC40;XC40;XB40;XA40;C40;XC40;XB40;XA40');
        Observer.Verify();
    end;
}
