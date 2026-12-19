// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: read of a function column and a field after the table changed outside the page, per route (ids 85583-85587)
// Fixtures used: Probe Observer (codeunit 69160); own objects as listed
// Probe (al-runtime-rs issue 6924 / PR 10984 review round 1): Last() after OpenView / OpenEdit / lookup variable. Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, F/X function column, E extension row trigger, F(..)/N(..) find triggers.
// Result (27.5, 28.5 and 29.0, identical): after an outside write the TestPage shows the old column and field value of the current row and runs nothing; a row read later (Next, Previous, GoToKey, walk) shows the new value. Same on OpenView, OpenEdit, lookup variable and extension column.
// CLAIM: After an outside write the TestPage shows the old column and field value of the current row and runs nothing; a row read later (Next, Previous, GoToKey, walk) shows the new value.
// BC versions: 27, 28, 29

codeunit 85583 "LOF Chg Log"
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

page 85584 "LOF Chg Fn"
{
    PageType = List;
    SourceTable = "LOF Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LOF Chg Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Rec.Name);
    end;
}

page 85585 "LOF Chg ExtBase"
{
    PageType = List;
    SourceTable = "LOF Row";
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

    var
        Log: Codeunit "LOF Chg Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

pageextension 85586 "LOF Chg Ext" extends "LOF Chg ExtBase"
{
    layout
    {
        addafter(Name)
        {
            field(CalcCol; Calc()) { ApplicationArea = All; }
        }
    }

    local procedure Calc(): Text
    begin
        Log.Add('X' + Format(Rec.Id));
        exit('x' + Rec.Name);
    end;

    var
        Log: Codeunit "LOF Chg Log";
}

codeunit 85587 "LOF Chg Tests"
{
    Subtype = Test;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LOF Chg Log";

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

    local procedure Change(Id: Integer)
    var
        Row: Record "LOF Row";
    begin
        Row.Get(Id);
        Row.Name := 'C' + Format(Id);
        Row.Modify();
    end;

    local procedure Show(Tag: Text; var P: TestPage "LOF Chg Fn")
    begin
        Observer.Observe(Tag + 'Id', P.Id.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure ShowExt(Tag: Text; var P: TestPage "LOF Chg ExtBase")
    begin
        Observer.Observe(Tag + 'Id', P.Id.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Small(var P: TestPage "LOF Chg Fn")
    begin
        Show('open', P);
        Change(1);
        Change(2);
        Show('afterChange', P);
        Observer.Observe('next', Format(P.Next()));
        Show('next', P);
        Observer.Observe('prev', Format(P.Previous()));
        Show('prev', P);
    end;

    local procedure Big(var P: TestPage "LOF Chg Fn")
    begin
        Show('open', P);
        Change(1);
        Change(30);
        Show('afterChange', P);
        Observer.Observe('last', Format(P.Last()));
        Show('last', P);
        Observer.Observe('goto30', Format(P.GoToKey(30)));
        Show('goto30', P);
        Observer.Observe('goto1', Format(P.GoToKey(1)));
        Show('goto1', P);
    end;

    local procedure SmallExt(var P: TestPage "LOF Chg ExtBase")
    begin
        ShowExt('open', P);
        Change(1);
        Change(2);
        ShowExt('afterChange', P);
        Observer.Observe('next', Format(P.Next()));
        ShowExt('next', P);
        Observer.Observe('prev', Format(P.Previous()));
        ShowExt('prev', P);
    end;

    local procedure BigExt(var P: TestPage "LOF Chg ExtBase")
    begin
        ShowExt('open', P);
        Change(1);
        Change(30);
        ShowExt('afterChange', P);
        Observer.Observe('last', Format(P.Last()));
        ShowExt('last', P);
        Observer.Observe('goto30', Format(P.GoToKey(30)));
        ShowExt('goto30', P);
        Observer.Observe('goto1', Format(P.GoToKey(1)));
        ShowExt('goto1', P);
    end;

    [ModalPageHandler]
    procedure SmallHandler(var P: TestPage "LOF Chg Fn")
    begin
        Small(P);
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BigHandler(var P: TestPage "LOF Chg Fn")
    begin
        Big(P);
        P.OK().Invoke();
    end;

    [Test]
    procedure ChgSmall_OpenView_5Rows()
    var
        P: TestPage "LOF Chg Fn";
    begin
        Initialize(5);
        P.OpenView();
        Small(P);
        P.Close();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'vN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '15:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R1;R1;F1;C1;F1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'vN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextId', '2');
        Observer.Expect('nextCol', 'vC2');
        Observer.Expect('nextName', 'C2');
        Observer.Expect('nextLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevId', '1');
        Observer.Expect('prevCol', 'vC1');
        Observer.Expect('prevName', 'C1');
        Observer.Expect('prevLog', '5:R1;R1;F1;C1;F1');
        Observer.Verify();
    end;

    [Test]
    procedure ChgSmall_OpenEdit_5Rows()
    var
        P: TestPage "LOF Chg Fn";
    begin
        Initialize(5);
        P.OpenEdit();
        Small(P);
        P.Close();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'vN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '15:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R1;R1;F1;C1;F1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'vN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextId', '2');
        Observer.Expect('nextCol', 'vC2');
        Observer.Expect('nextName', 'C2');
        Observer.Expect('nextLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevId', '1');
        Observer.Expect('prevCol', 'vC1');
        Observer.Expect('prevName', 'C1');
        Observer.Expect('prevLog', '5:R1;R1;F1;C1;F1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SmallHandler')]
    procedure ChgSmall_LookupVar_5Rows()
    var
        Pg: Page "LOF Chg Fn";
    begin
        Initialize(5);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'vN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '15:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R1;R1;F1;C1;F1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'vN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextId', '2');
        Observer.Expect('nextCol', 'vC2');
        Observer.Expect('nextName', 'C2');
        Observer.Expect('nextLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevId', '1');
        Observer.Expect('prevCol', 'vC1');
        Observer.Expect('prevName', 'C1');
        Observer.Expect('prevLog', '5:R1;R1;F1;C1;F1');
        Observer.Verify();
    end;

    [Test]
    procedure ChgSmall_ExtColumn_OpenView_5Rows()
    var
        P: TestPage "LOF Chg ExtBase";
    begin
        Initialize(5);
        P.OpenView();
        SmallExt(P);
        P.Close();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'xN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '15:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R1;R1;X1;C1;X1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'xN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextId', '2');
        Observer.Expect('nextCol', 'xC2');
        Observer.Expect('nextName', 'C2');
        Observer.Expect('nextLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevId', '1');
        Observer.Expect('prevCol', 'xC1');
        Observer.Expect('prevName', 'C1');
        Observer.Expect('prevLog', '5:R1;R1;X1;C1;X1');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBig_OpenView_41Rows()
    var
        P: TestPage "LOF Chg Fn";
    begin
        Initialize(41);
        P.OpenView();
        Big(P);
        P.Close();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'vN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'vN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastId', '41');
        Observer.Expect('lastCol', 'vN41');
        Observer.Expect('lastName', 'N41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto30', 'Yes');
        Observer.Expect('goto30Id', '30');
        Observer.Expect('goto30Col', 'vC30');
        Observer.Expect('goto30Name', 'C30');
        Observer.Expect('goto30Log', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('goto1', 'Yes');
        Observer.Expect('goto1Id', '1');
        Observer.Expect('goto1Col', 'vC1');
        Observer.Expect('goto1Name', 'C1');
        Observer.Expect('goto1Log', '5:R1;R1;F1;C1;F1');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBig_OpenEdit_41Rows()
    var
        P: TestPage "LOF Chg Fn";
    begin
        Initialize(41);
        P.OpenEdit();
        Big(P);
        P.Close();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'vN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'vN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastId', '41');
        Observer.Expect('lastCol', 'vN41');
        Observer.Expect('lastName', 'N41');
        Observer.Expect('lastLog', '51:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;F0;C0;F0;R41;R41;F41;C41;F41');
        Observer.Expect('goto30', 'Yes');
        Observer.Expect('goto30Id', '30');
        Observer.Expect('goto30Col', 'vC30');
        Observer.Expect('goto30Name', 'C30');
        Observer.Expect('goto30Log', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('goto1', 'Yes');
        Observer.Expect('goto1Id', '1');
        Observer.Expect('goto1Col', 'vC1');
        Observer.Expect('goto1Name', 'C1');
        Observer.Expect('goto1Log', '5:R1;R1;F1;C1;F1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BigHandler')]
    procedure ChgBig_LookupVar_41Rows()
    var
        Pg: Page "LOF Chg Fn";
    begin
        Initialize(41);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'vN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'vN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastId', '41');
        Observer.Expect('lastCol', 'vN41');
        Observer.Expect('lastName', 'N41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto30', 'Yes');
        Observer.Expect('goto30Id', '30');
        Observer.Expect('goto30Col', 'vC30');
        Observer.Expect('goto30Name', 'C30');
        Observer.Expect('goto30Log', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('goto1', 'Yes');
        Observer.Expect('goto1Id', '1');
        Observer.Expect('goto1Col', 'vC1');
        Observer.Expect('goto1Name', 'C1');
        Observer.Expect('goto1Log', '5:R1;R1;F1;C1;F1');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBig_ExtColumn_OpenView_41Rows()
    var
        P: TestPage "LOF Chg ExtBase";
    begin
        Initialize(41);
        P.OpenView();
        BigExt(P);
        P.Close();
        Observer.Expect('openId', '1');
        Observer.Expect('openCol', 'xN1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('afterChangeId', '1');
        Observer.Expect('afterChangeCol', 'xN1');
        Observer.Expect('afterChangeName', 'N1');
        Observer.Expect('afterChangeLog', '0:');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastId', '41');
        Observer.Expect('lastCol', 'xN41');
        Observer.Expect('lastName', 'N41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto30', 'Yes');
        Observer.Expect('goto30Id', '30');
        Observer.Expect('goto30Col', 'xC30');
        Observer.Expect('goto30Name', 'C30');
        Observer.Expect('goto30Log', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('goto1', 'Yes');
        Observer.Expect('goto1Id', '1');
        Observer.Expect('goto1Col', 'xC1');
        Observer.Expect('goto1Name', 'C1');
        Observer.Expect('goto1Log', '5:R1;R1;X1;C1;X1');
        Observer.Verify();
    end;
}
