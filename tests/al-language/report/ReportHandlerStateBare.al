// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: what calls on one report variable do with a [ReportHandler] bound is what is under test
// Fixtures used: tables 95292 and 95293 of ReportHandlerStatePage.al; own report 95025 and codeunit 95294
// State table of one report variable, a dataset report without a declared request page. A test holds many cells. A cell is a plan of steps of the
// test, a plan of steps of the handler, and whether the handler or the test inserts a row afterwards.
// Steps: 1 0 UseRequestPage(true/false), X Execute, W Print, S SaveAs (answer not used), s SaveAs (answer used),
// q RunRequestPage, o Run, U RunModal, C Clear, each on the variable; static: n RunModal(id), f RunModal(id,false,false),
// t RunModal(id,true,false), r Run(id), g Run(id,false,false), Q RunRequestPage(id). In a handler plan > switches from
// the handed variable to a second variable of the handler.
// Log tokens: i OnInitReport, p request page OnInit, O OnOpenPage, r OnPreReport, H handler call, w the handler
// inserted, + and - the UseRequestPage() getter, !B "a transaction must be started", !R "has been run", . end.
// Every log is what BC 28.5 wrote.
// BC versions: 27, 28, 29

codeunit 95294 "RHS Log Bare"
{
    SingleInstance = true;

    var
        Text: TextBuilder;
        Calls: Integer;
        Plan: Text;
        Arm: Text;
        IsGetter: Boolean;
        IsQuiet: Boolean;
        IsArmed: Boolean;

    procedure Add(Entry: Text)
    begin
        if not IsQuiet then
            Text.Append(Entry);
    end;

    procedure Take() Result: Text
    begin
        Result := Text.ToText();
        Text.Clear();
    end;

    procedure NextCall(): Integer
    begin
        Calls += 1;
        exit(Calls);
    end;

    procedure Set(NewPlan: Text; NewArm: Text; NewGetter: Boolean)
    begin
        Text.Clear();
        Calls := 0;
        Plan := NewPlan;
        Arm := NewArm;
        IsGetter := NewGetter;
        IsQuiet := false;
        IsArmed := false;
    end;

    procedure GetPlan(): Text
    begin
        exit(Plan);
    end;

    procedure LastStep(Who: Text)
    begin
        if Arm = Who then
            IsArmed := true;
    end;

    procedure Armed(): Boolean
    begin
        exit(IsArmed);
    end;

    procedure Getter(): Boolean
    begin
        exit(IsGetter);
    end;

    procedure SetQuiet()
    begin
        IsQuiet := true;
    end;

    procedure Quiet(): Boolean
    begin
        exit(IsQuiet);
    end;

    procedure Flag(Value: Boolean)
    begin
        if Value then
            Add('+')
        else
            Add('-');
    end;

    procedure Ended()
    begin
        case GetLastErrorText() of
            'end':
                Add('.');
            'The object has been run. Use the function CLEAR(Report).':
                Add('!R');
            'A transaction must be started before changes can be made to the database.':
                Add('!B');
            else
                Add('!' + CopyStr(GetLastErrorText(), 1, 60));
        end;
    end;
}

report 95025 "RHS Bare"
{
    UsageCategory = None;
    

    dataset
    {
        dataitem(Row; "RHS Row")
        {
            column(Id_Row; Id) { }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('i');
    end;

    trigger OnPreReport()
    begin
        Log.Add('r');
    end;

    var
        Log: Codeunit "RHS Log Bare";
}

codeunit 95298 "RHS Bare State Tests"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test_1()
    begin
        Cell('o', '', 'T', false, 'iH!B');
        Cell('o', '', '', true, 'iH+oi+.');
        Cell('U', '', 'T', false, 'iH!B');
        Cell('U', '', '', true, 'iH+U+.');
        Cell('X', '', 'T', false, 'iHwX.');
        Cell('X', '', '', true, 'iH-X-.');
        Cell('W', '', 'T', false, 'iHwW.');
        Cell('W', '', '', true, 'iH-W-.');
        Cell('S', '', 'T', false, 'irS.');
        Cell('S', '', '', true, 'irS+.');
        Cell('s', '', 'T', false, 'ir+s.');
        Cell('s', '', '', true, 'ir+s+.');
        Cell('q', '', 'T', false, 'iH!B');
        Cell('q', '', '', true, 'iH+q+.');
        Cell('1o', '', 'T', false, 'i1H!B');
        Cell('1o', '', '', true, 'i1+H+oi+.');
        Cell('1U', '', 'T', false, 'i1H!B');
        Cell('1U', '', '', true, 'i1+H+U+.');
        Cell('1X', '', 'T', false, 'i1HwX.');
        Cell('1X', '', '', true, 'i1+H-X-.');
        Cell('1W', '', 'T', false, 'i1HwW.');
        Cell('1W', '', '', true, 'i1+H-W-.');
        Cell('1S', '', 'T', false, 'i1rS.');
        Cell('1S', '', '', true, 'i1+rS+.');
        Cell('1s', '', 'T', false, 'i1r+s.');
        Cell('1s', '', '', true, 'i1+r+s+.');
        Cell('1q', '', 'T', false, 'i1H!B');
        Cell('1q', '', '', true, 'i1+H+q+.');
        Cell('0o', '', 'T', false, 'i0Hwo.');
        Cell('0o', '', '', true, 'i0-H-oi+.');
        Cell('0U', '', 'T', false, 'i0HwU.');
        Cell('0U', '', '', true, 'i0-H-U-.');
        Cell('0X', '', 'T', false, 'i0HwX.');
        Cell('0X', '', '', true, 'i0-H-X-.');
        Cell('0W', '', 'T', false, 'i0HwW.');
        Cell('0W', '', '', true, 'i0-H-W-.');
        Cell('0S', '', 'T', false, 'i0rS.');
        Cell('0S', '', '', true, 'i0-rS-.');
        Cell('0s', '', 'T', false, 'i0r+s.');
        Cell('0s', '', '', true, 'i0-r+s-.');
        Cell('0q', '', 'T', false, 'i0H!B');
        Cell('0q', '', '', true, 'i0-H+q+.');
        Cell('Xo', '', 'T', false, 'iHXHwo.');
        Cell('Xo', '', '', true, 'iH-X-H-oi+.');
        Cell('XU', '', 'T', false, 'iHXHwU.');
        Cell('XU', '', '', true, 'iH-X-H-U-.');
        Cell('XX', '', 'T', false, 'iHXHwX.');
        Cell('XX', '', '', true, 'iH-X-H-X-.');
        Cell('XW', '', 'T', false, 'iHXHwW.');
        Cell('XW', '', '', true, 'iH-X-H-W-.');
        Cell('XS', '', 'T', false, 'iHXrS.');
        Cell('XS', '', '', true, 'iH-X-rS-.');
        Cell('Xs', '', 'T', false, 'iHXr+s.');
        Cell('Xs', '', '', true, 'iH-X-r+s-.');
        Cell('Xq', '', 'T', false, 'iHXH!B');
        Cell('Xq', '', '', true, 'iH-X-H+q+.');
        Cell('Wo', '', 'T', false, 'iHWHwo.');
        Cell('Wo', '', '', true, 'iH-W-H-oi+.');
        Cell('WU', '', 'T', false, 'iHWHwU.');
        Cell('WU', '', '', true, 'iH-W-H-U-.');
        Cell('WX', '', 'T', false, 'iHWHwX.');
        Cell('WX', '', '', true, 'iH-W-H-X-.');
        Cell('WW', '', 'T', false, 'iHWHwW.');
        Cell('WW', '', '', true, 'iH-W-H-W-.');
        Cell('WS', '', 'T', false, 'iHWrS.');
        Cell('WS', '', '', true, 'iH-W-rS-.');
        Cell('Ws', '', 'T', false, 'iHWr+s.');
        Cell('Ws', '', '', true, 'iH-W-r+s-.');
        Cell('Wq', '', 'T', false, 'iHWH!B');
        Cell('Wq', '', '', true, 'iH-W-H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test_2()
    begin
        Cell('So', '', 'T', false, 'irSH!B');
        Cell('So', '', '', true, 'irS+H+oi+.');
        Cell('SU', '', 'T', false, 'irSH!B');
        Cell('SU', '', '', true, 'irS+H+U+.');
        Cell('SX', '', 'T', false, 'irSHwX.');
        Cell('SX', '', '', true, 'irS+H-X-.');
        Cell('SW', '', 'T', false, 'irSHwW.');
        Cell('SW', '', '', true, 'irS+H-W-.');
        Cell('SS', '', 'T', false, 'irS!R');
        Cell('SS', '', '', true, 'irS+!R+');
        Cell('Ss', '', 'T', false, 'irS-s.');
        Cell('Ss', '', '', true, 'irS+-s+.');
        Cell('Sq', '', 'T', false, 'irSH!B');
        Cell('Sq', '', '', true, 'irS+H+q+.');
        Cell('qo', '', 'T', false, 'iHqH!B');
        Cell('qo', '', '', true, 'iH+q+H+oi+.');
        Cell('qU', '', 'T', false, 'iHqH!B');
        Cell('qU', '', '', true, 'iH+q+H+U+.');
        Cell('qX', '', 'T', false, 'iHqHwX.');
        Cell('qX', '', '', true, 'iH+q+H-X-.');
        Cell('qW', '', 'T', false, 'iHqHwW.');
        Cell('qW', '', '', true, 'iH+q+H-W-.');
        Cell('qS', '', 'T', false, 'iHqrS.');
        Cell('qS', '', '', true, 'iH+q+rS+.');
        Cell('qs', '', 'T', false, 'iHqr+s.');
        Cell('qs', '', '', true, 'iH+q+r+s+.');
        Cell('qq', '', 'T', false, 'iHqH!B');
        Cell('qq', '', '', true, 'iH+q+H+q+.');
        Cell('oo', '', 'T', false, 'iHoiH!B');
        Cell('oo', '', '', true, 'iH+oi+H+oi+.');
        Cell('oU', '', 'T', false, 'iHoiH!B');
        Cell('oU', '', '', true, 'iH+oi+H+U+.');
        Cell('oX', '', 'T', false, 'iHoiHwX.');
        Cell('oX', '', '', true, 'iH+oi+H-X-.');
        Cell('oW', '', 'T', false, 'iHoiHwW.');
        Cell('oW', '', '', true, 'iH+oi+H-W-.');
        Cell('oS', '', 'T', false, 'iHoirS.');
        Cell('oS', '', '', true, 'iH+oi+rS+.');
        Cell('os', '', 'T', false, 'iHoir+s.');
        Cell('os', '', '', true, 'iH+oi+r+s+.');
        Cell('oq', '', 'T', false, 'iHoiH!B');
        Cell('oq', '', '', true, 'iH+oi+H+q+.');
        Cell('Uo', '', 'T', false, 'iHUH!B');
        Cell('Uo', '', '', true, 'iH+U+H+oi+.');
        Cell('UU', '', 'T', false, 'iHUH!B');
        Cell('UU', '', '', true, 'iH+U+H+U+.');
        Cell('UX', '', 'T', false, 'iHUHwX.');
        Cell('UX', '', '', true, 'iH+U+H-X-.');
        Cell('UW', '', 'T', false, 'iHUHwW.');
        Cell('UW', '', '', true, 'iH+U+H-W-.');
        Cell('US', '', 'T', false, 'iHUrS.');
        Cell('US', '', '', true, 'iH+U+rS+.');
        Cell('Us', '', 'T', false, 'iHUr+s.');
        Cell('Us', '', '', true, 'iH+U+r+s+.');
        Cell('Uq', '', 'T', false, 'iHUH!B');
        Cell('Uq', '', '', true, 'iH+U+H+q+.');
        Cell('Co', '', 'T', false, 'CiH!B');
        Cell('Co', '', '', true, 'Ci+H+oi+.');
        Cell('CU', '', 'T', false, 'CiH!B');
        Cell('CU', '', '', true, 'Ci+H+U+.');
        Cell('CX', '', 'T', false, 'CiHwX.');
        Cell('CX', '', '', true, 'Ci+H-X-.');
        Cell('CW', '', 'T', false, 'CiHwW.');
        Cell('CW', '', '', true, 'Ci+H-W-.');
        Cell('CS', '', 'T', false, 'CirS.');
        Cell('CS', '', '', true, 'Ci+rS+.');
        Cell('Cs', '', 'T', false, 'Cir+s.');
        Cell('Cs', '', '', true, 'Ci+r+s+.');
        Cell('Cq', '', 'T', false, 'CiH!B');
        Cell('Cq', '', '', true, 'Ci+H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_n_1()
    begin
        Cell('n', 'o', 'H', false, 'iHH!B');
        Cell('n', 'o', '', true, 'iH+H+oi+ni+.');
        Cell('n', 'U', 'H', false, 'iHH!B');
        Cell('n', 'U', '', true, 'iH+H+U+ni+.');
        Cell('n', 'X', 'H', false, 'iHH!B');
        Cell('n', 'X', '', true, 'iH+H-X-ni+.');
        Cell('n', 'W', 'H', false, 'iHH!B');
        Cell('n', 'W', '', true, 'iH+H-W-ni+.');
        Cell('n', 'S', 'H', false, 'iHrSn.');
        Cell('n', 'S', '', true, 'iH+rS+ni+.');
        Cell('n', 's', 'H', false, 'iHr+sn.');
        Cell('n', 's', '', true, 'iH+r+s+ni+.');
        Cell('n', 'q', 'H', false, 'iHH!B');
        Cell('n', 'q', '', true, 'iH+H+q+ni+.');
        Cell('n', '1o', 'H', false, 'iH1H!B');
        Cell('n', '1o', '', true, 'iH+1+H+oi+ni+.');
        Cell('n', '1U', 'H', false, 'iH1H!B');
        Cell('n', '1U', '', true, 'iH+1+H+U+ni+.');
        Cell('n', '1X', 'H', false, 'iH1H!B');
        Cell('n', '1X', '', true, 'iH+1+H-X-ni+.');
        Cell('n', '1W', 'H', false, 'iH1H!B');
        Cell('n', '1W', '', true, 'iH+1+H-W-ni+.');
        Cell('n', '1S', 'H', false, 'iH1rSn.');
        Cell('n', '1S', '', true, 'iH+1+rS+ni+.');
        Cell('n', '1s', 'H', false, 'iH1r+sn.');
        Cell('n', '1s', '', true, 'iH+1+r+s+ni+.');
        Cell('n', '1q', 'H', false, 'iH1H!B');
        Cell('n', '1q', '', true, 'iH+1+H+q+ni+.');
        Cell('n', '0o', 'H', false, 'iH0H!B');
        Cell('n', '0o', '', true, 'iH+0-H-oi+ni+.');
        Cell('n', '0U', 'H', false, 'iH0H!B');
        Cell('n', '0U', '', true, 'iH+0-H-U-ni+.');
        Cell('n', '0X', 'H', false, 'iH0H!B');
        Cell('n', '0X', '', true, 'iH+0-H-X-ni+.');
        Cell('n', '0W', 'H', false, 'iH0H!B');
        Cell('n', '0W', '', true, 'iH+0-H-W-ni+.');
        Cell('n', '0S', 'H', false, 'iH0rSn.');
        Cell('n', '0S', '', true, 'iH+0-rS-ni+.');
        Cell('n', '0s', 'H', false, 'iH0r+sn.');
        Cell('n', '0s', '', true, 'iH+0-r+s-ni+.');
        Cell('n', '0q', 'H', false, 'iH0H!B');
        Cell('n', '0q', '', true, 'iH+0-H+q+ni+.');
        Cell('n', 'Xo', 'H', false, 'iHHXH!B');
        Cell('n', 'Xo', '', true, 'iH+H-X-H-oi+ni+.');
        Cell('n', 'XU', 'H', false, 'iHHXH!B');
        Cell('n', 'XU', '', true, 'iH+H-X-H-U-ni+.');
        Cell('n', 'XX', 'H', false, 'iHHXH!B');
        Cell('n', 'XX', '', true, 'iH+H-X-H-X-ni+.');
        Cell('n', 'XW', 'H', false, 'iHHXH!B');
        Cell('n', 'XW', '', true, 'iH+H-X-H-W-ni+.');
        Cell('n', 'XS', 'H', false, 'iHHXrSn.');
        Cell('n', 'XS', '', true, 'iH+H-X-rS-ni+.');
        Cell('n', 'Xs', 'H', false, 'iHHXr+sn.');
        Cell('n', 'Xs', '', true, 'iH+H-X-r+s-ni+.');
        Cell('n', 'Xq', 'H', false, 'iHHXH!B');
        Cell('n', 'Xq', '', true, 'iH+H-X-H+q+ni+.');
        Cell('n', 'Wo', 'H', false, 'iHHWH!B');
        Cell('n', 'Wo', '', true, 'iH+H-W-H-oi+ni+.');
        Cell('n', 'WU', 'H', false, 'iHHWH!B');
        Cell('n', 'WU', '', true, 'iH+H-W-H-U-ni+.');
        Cell('n', 'WX', 'H', false, 'iHHWH!B');
        Cell('n', 'WX', '', true, 'iH+H-W-H-X-ni+.');
        Cell('n', 'WW', 'H', false, 'iHHWH!B');
        Cell('n', 'WW', '', true, 'iH+H-W-H-W-ni+.');
        Cell('n', 'WS', 'H', false, 'iHHWrSn.');
        Cell('n', 'WS', '', true, 'iH+H-W-rS-ni+.');
        Cell('n', 'Ws', 'H', false, 'iHHWr+sn.');
        Cell('n', 'Ws', '', true, 'iH+H-W-r+s-ni+.');
        Cell('n', 'Wq', 'H', false, 'iHHWH!B');
        Cell('n', 'Wq', '', true, 'iH+H-W-H+q+ni+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_n_2()
    begin
        Cell('n', 'So', 'H', false, 'iHrSH!B');
        Cell('n', 'So', '', true, 'iH+rS+H+oi+ni+.');
        Cell('n', 'SU', 'H', false, 'iHrSH!B');
        Cell('n', 'SU', '', true, 'iH+rS+H+U+ni+.');
        Cell('n', 'SX', 'H', false, 'iHrSH!B');
        Cell('n', 'SX', '', true, 'iH+rS+H-X-ni+.');
        Cell('n', 'SW', 'H', false, 'iHrSH!B');
        Cell('n', 'SW', '', true, 'iH+rS+H-W-ni+.');
        Cell('n', 'SS', 'H', false, 'iHrS!R');
        Cell('n', 'SS', '', true, 'iH+rS+!Ri+');
        Cell('n', 'Ss', 'H', false, 'iHrS-sn.');
        Cell('n', 'Ss', '', true, 'iH+rS+-s+ni+.');
        Cell('n', 'Sq', 'H', false, 'iHrSH!B');
        Cell('n', 'Sq', '', true, 'iH+rS+H+q+ni+.');
        Cell('n', 'qo', 'H', false, 'iHHqH!B');
        Cell('n', 'qo', '', true, 'iH+H+q+H+oi+ni+.');
        Cell('n', 'qU', 'H', false, 'iHHqH!B');
        Cell('n', 'qU', '', true, 'iH+H+q+H+U+ni+.');
        Cell('n', 'qX', 'H', false, 'iHHqH!B');
        Cell('n', 'qX', '', true, 'iH+H+q+H-X-ni+.');
        Cell('n', 'qW', 'H', false, 'iHHqH!B');
        Cell('n', 'qW', '', true, 'iH+H+q+H-W-ni+.');
        Cell('n', 'qS', 'H', false, 'iHHqrSn.');
        Cell('n', 'qS', '', true, 'iH+H+q+rS+ni+.');
        Cell('n', 'qs', 'H', false, 'iHHqr+sn.');
        Cell('n', 'qs', '', true, 'iH+H+q+r+s+ni+.');
        Cell('n', 'qq', 'H', false, 'iHHqH!B');
        Cell('n', 'qq', '', true, 'iH+H+q+H+q+ni+.');
        Cell('n', 'oo', 'H', false, 'iHHoiH!B');
        Cell('n', 'oo', '', true, 'iH+H+oi+H+oi+ni+.');
        Cell('n', 'oU', 'H', false, 'iHHoiH!B');
        Cell('n', 'oU', '', true, 'iH+H+oi+H+U+ni+.');
        Cell('n', 'oX', 'H', false, 'iHHoiH!B');
        Cell('n', 'oX', '', true, 'iH+H+oi+H-X-ni+.');
        Cell('n', 'oW', 'H', false, 'iHHoiH!B');
        Cell('n', 'oW', '', true, 'iH+H+oi+H-W-ni+.');
        Cell('n', 'oS', 'H', false, 'iHHoirSn.');
        Cell('n', 'oS', '', true, 'iH+H+oi+rS+ni+.');
        Cell('n', 'os', 'H', false, 'iHHoir+sn.');
        Cell('n', 'os', '', true, 'iH+H+oi+r+s+ni+.');
        Cell('n', 'oq', 'H', false, 'iHHoiH!B');
        Cell('n', 'oq', '', true, 'iH+H+oi+H+q+ni+.');
        Cell('n', 'Uo', 'H', false, 'iHHUH!B');
        Cell('n', 'Uo', '', true, 'iH+H+U+H+oi+ni+.');
        Cell('n', 'UU', 'H', false, 'iHHUH!B');
        Cell('n', 'UU', '', true, 'iH+H+U+H+U+ni+.');
        Cell('n', 'UX', 'H', false, 'iHHUH!B');
        Cell('n', 'UX', '', true, 'iH+H+U+H-X-ni+.');
        Cell('n', 'UW', 'H', false, 'iHHUH!B');
        Cell('n', 'UW', '', true, 'iH+H+U+H-W-ni+.');
        Cell('n', 'US', 'H', false, 'iHHUrSn.');
        Cell('n', 'US', '', true, 'iH+H+U+rS+ni+.');
        Cell('n', 'Us', 'H', false, 'iHHUr+sn.');
        Cell('n', 'Us', '', true, 'iH+H+U+r+s+ni+.');
        Cell('n', 'Uq', 'H', false, 'iHHUH!B');
        Cell('n', 'Uq', '', true, 'iH+H+U+H+q+ni+.');
        Cell('n', 'Co', 'H', false, 'iHCiH!B');
        Cell('n', 'Co', '', true, 'iH+Ci+H+oi+ni+.');
        Cell('n', 'CU', 'H', false, 'iHCiH!B');
        Cell('n', 'CU', '', true, 'iH+Ci+H+U+ni+.');
        Cell('n', 'CX', 'H', false, 'iHCiH!B');
        Cell('n', 'CX', '', true, 'iH+Ci+H-X-ni+.');
        Cell('n', 'CW', 'H', false, 'iHCiH!B');
        Cell('n', 'CW', '', true, 'iH+Ci+H-W-ni+.');
        Cell('n', 'CS', 'H', false, 'iHCirSn.');
        Cell('n', 'CS', '', true, 'iH+Ci+rS+ni+.');
        Cell('n', 'Cs', 'H', false, 'iHCir+sn.');
        Cell('n', 'Cs', '', true, 'iH+Ci+r+s+ni+.');
        Cell('n', 'Cq', 'H', false, 'iHCiH!B');
        Cell('n', 'Cq', '', true, 'iH+Ci+H+q+ni+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_n_1()
    begin
        Cell('n', '>o', 'H', false, 'iHiH!B');
        Cell('n', '>o', '', true, 'iH+iH+oi+ni+.');
        Cell('n', '>U', 'H', false, 'iHiH!B');
        Cell('n', '>U', '', true, 'iH+iH+U+ni+.');
        Cell('n', '>X', 'H', false, 'iHiH!B');
        Cell('n', '>X', '', true, 'iH+iH-X-ni+.');
        Cell('n', '>W', 'H', false, 'iHiH!B');
        Cell('n', '>W', '', true, 'iH+iH-W-ni+.');
        Cell('n', '>S', 'H', false, 'iHirSn.');
        Cell('n', '>S', '', true, 'iH+irS+ni+.');
        Cell('n', '>s', 'H', false, 'iHir+sn.');
        Cell('n', '>s', '', true, 'iH+ir+s+ni+.');
        Cell('n', '>q', 'H', false, 'iHiH!B');
        Cell('n', '>q', '', true, 'iH+iH+q+ni+.');
        Cell('n', '>1o', 'H', false, 'iHi1H!B');
        Cell('n', '>1o', '', true, 'iH+i1+H+oi+ni+.');
        Cell('n', '>1U', 'H', false, 'iHi1H!B');
        Cell('n', '>1U', '', true, 'iH+i1+H+U+ni+.');
        Cell('n', '>1X', 'H', false, 'iHi1H!B');
        Cell('n', '>1X', '', true, 'iH+i1+H-X-ni+.');
        Cell('n', '>1W', 'H', false, 'iHi1H!B');
        Cell('n', '>1W', '', true, 'iH+i1+H-W-ni+.');
        Cell('n', '>1S', 'H', false, 'iHi1rSn.');
        Cell('n', '>1S', '', true, 'iH+i1+rS+ni+.');
        Cell('n', '>1s', 'H', false, 'iHi1r+sn.');
        Cell('n', '>1s', '', true, 'iH+i1+r+s+ni+.');
        Cell('n', '>1q', 'H', false, 'iHi1H!B');
        Cell('n', '>1q', '', true, 'iH+i1+H+q+ni+.');
        Cell('n', '>0o', 'H', false, 'iHi0H!B');
        Cell('n', '>0o', '', true, 'iH+i0-H-oi+ni+.');
        Cell('n', '>0U', 'H', false, 'iHi0H!B');
        Cell('n', '>0U', '', true, 'iH+i0-H-U-ni+.');
        Cell('n', '>0X', 'H', false, 'iHi0H!B');
        Cell('n', '>0X', '', true, 'iH+i0-H-X-ni+.');
        Cell('n', '>0W', 'H', false, 'iHi0H!B');
        Cell('n', '>0W', '', true, 'iH+i0-H-W-ni+.');
        Cell('n', '>0S', 'H', false, 'iHi0rSn.');
        Cell('n', '>0S', '', true, 'iH+i0-rS-ni+.');
        Cell('n', '>0s', 'H', false, 'iHi0r+sn.');
        Cell('n', '>0s', '', true, 'iH+i0-r+s-ni+.');
        Cell('n', '>0q', 'H', false, 'iHi0H!B');
        Cell('n', '>0q', '', true, 'iH+i0-H+q+ni+.');
        Cell('n', '>Xo', 'H', false, 'iHiHXH!B');
        Cell('n', '>Xo', '', true, 'iH+iH-X-H-oi+ni+.');
        Cell('n', '>XU', 'H', false, 'iHiHXH!B');
        Cell('n', '>XU', '', true, 'iH+iH-X-H-U-ni+.');
        Cell('n', '>XX', 'H', false, 'iHiHXH!B');
        Cell('n', '>XX', '', true, 'iH+iH-X-H-X-ni+.');
        Cell('n', '>XW', 'H', false, 'iHiHXH!B');
        Cell('n', '>XW', '', true, 'iH+iH-X-H-W-ni+.');
        Cell('n', '>XS', 'H', false, 'iHiHXrSn.');
        Cell('n', '>XS', '', true, 'iH+iH-X-rS-ni+.');
        Cell('n', '>Xs', 'H', false, 'iHiHXr+sn.');
        Cell('n', '>Xs', '', true, 'iH+iH-X-r+s-ni+.');
        Cell('n', '>Xq', 'H', false, 'iHiHXH!B');
        Cell('n', '>Xq', '', true, 'iH+iH-X-H+q+ni+.');
        Cell('n', '>Wo', 'H', false, 'iHiHWH!B');
        Cell('n', '>Wo', '', true, 'iH+iH-W-H-oi+ni+.');
        Cell('n', '>WU', 'H', false, 'iHiHWH!B');
        Cell('n', '>WU', '', true, 'iH+iH-W-H-U-ni+.');
        Cell('n', '>WX', 'H', false, 'iHiHWH!B');
        Cell('n', '>WX', '', true, 'iH+iH-W-H-X-ni+.');
        Cell('n', '>WW', 'H', false, 'iHiHWH!B');
        Cell('n', '>WW', '', true, 'iH+iH-W-H-W-ni+.');
        Cell('n', '>WS', 'H', false, 'iHiHWrSn.');
        Cell('n', '>WS', '', true, 'iH+iH-W-rS-ni+.');
        Cell('n', '>Ws', 'H', false, 'iHiHWr+sn.');
        Cell('n', '>Ws', '', true, 'iH+iH-W-r+s-ni+.');
        Cell('n', '>Wq', 'H', false, 'iHiHWH!B');
        Cell('n', '>Wq', '', true, 'iH+iH-W-H+q+ni+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_n_2()
    begin
        Cell('n', '>So', 'H', false, 'iHirSH!B');
        Cell('n', '>So', '', true, 'iH+irS+H+oi+ni+.');
        Cell('n', '>SU', 'H', false, 'iHirSH!B');
        Cell('n', '>SU', '', true, 'iH+irS+H+U+ni+.');
        Cell('n', '>SX', 'H', false, 'iHirSH!B');
        Cell('n', '>SX', '', true, 'iH+irS+H-X-ni+.');
        Cell('n', '>SW', 'H', false, 'iHirSH!B');
        Cell('n', '>SW', '', true, 'iH+irS+H-W-ni+.');
        Cell('n', '>SS', 'H', false, 'iHirS!R');
        Cell('n', '>SS', '', true, 'iH+irS+!Ri+');
        Cell('n', '>Ss', 'H', false, 'iHirS-sn.');
        Cell('n', '>Ss', '', true, 'iH+irS+-s+ni+.');
        Cell('n', '>Sq', 'H', false, 'iHirSH!B');
        Cell('n', '>Sq', '', true, 'iH+irS+H+q+ni+.');
        Cell('n', '>qo', 'H', false, 'iHiHqH!B');
        Cell('n', '>qo', '', true, 'iH+iH+q+H+oi+ni+.');
        Cell('n', '>qU', 'H', false, 'iHiHqH!B');
        Cell('n', '>qU', '', true, 'iH+iH+q+H+U+ni+.');
        Cell('n', '>qX', 'H', false, 'iHiHqH!B');
        Cell('n', '>qX', '', true, 'iH+iH+q+H-X-ni+.');
        Cell('n', '>qW', 'H', false, 'iHiHqH!B');
        Cell('n', '>qW', '', true, 'iH+iH+q+H-W-ni+.');
        Cell('n', '>qS', 'H', false, 'iHiHqrSn.');
        Cell('n', '>qS', '', true, 'iH+iH+q+rS+ni+.');
        Cell('n', '>qs', 'H', false, 'iHiHqr+sn.');
        Cell('n', '>qs', '', true, 'iH+iH+q+r+s+ni+.');
        Cell('n', '>qq', 'H', false, 'iHiHqH!B');
        Cell('n', '>qq', '', true, 'iH+iH+q+H+q+ni+.');
        Cell('n', '>oo', 'H', false, 'iHiHoiH!B');
        Cell('n', '>oo', '', true, 'iH+iH+oi+H+oi+ni+.');
        Cell('n', '>oU', 'H', false, 'iHiHoiH!B');
        Cell('n', '>oU', '', true, 'iH+iH+oi+H+U+ni+.');
        Cell('n', '>oX', 'H', false, 'iHiHoiH!B');
        Cell('n', '>oX', '', true, 'iH+iH+oi+H-X-ni+.');
        Cell('n', '>oW', 'H', false, 'iHiHoiH!B');
        Cell('n', '>oW', '', true, 'iH+iH+oi+H-W-ni+.');
        Cell('n', '>oS', 'H', false, 'iHiHoirSn.');
        Cell('n', '>oS', '', true, 'iH+iH+oi+rS+ni+.');
        Cell('n', '>os', 'H', false, 'iHiHoir+sn.');
        Cell('n', '>os', '', true, 'iH+iH+oi+r+s+ni+.');
        Cell('n', '>oq', 'H', false, 'iHiHoiH!B');
        Cell('n', '>oq', '', true, 'iH+iH+oi+H+q+ni+.');
        Cell('n', '>Uo', 'H', false, 'iHiHUH!B');
        Cell('n', '>Uo', '', true, 'iH+iH+U+H+oi+ni+.');
        Cell('n', '>UU', 'H', false, 'iHiHUH!B');
        Cell('n', '>UU', '', true, 'iH+iH+U+H+U+ni+.');
        Cell('n', '>UX', 'H', false, 'iHiHUH!B');
        Cell('n', '>UX', '', true, 'iH+iH+U+H-X-ni+.');
        Cell('n', '>UW', 'H', false, 'iHiHUH!B');
        Cell('n', '>UW', '', true, 'iH+iH+U+H-W-ni+.');
        Cell('n', '>US', 'H', false, 'iHiHUrSn.');
        Cell('n', '>US', '', true, 'iH+iH+U+rS+ni+.');
        Cell('n', '>Us', 'H', false, 'iHiHUr+sn.');
        Cell('n', '>Us', '', true, 'iH+iH+U+r+s+ni+.');
        Cell('n', '>Uq', 'H', false, 'iHiHUH!B');
        Cell('n', '>Uq', '', true, 'iH+iH+U+H+q+ni+.');
        Cell('n', '>Co', 'H', false, 'iHCiH!B');
        Cell('n', '>Co', '', true, 'iH+Ci+H+oi+ni+.');
        Cell('n', '>CU', 'H', false, 'iHCiH!B');
        Cell('n', '>CU', '', true, 'iH+Ci+H+U+ni+.');
        Cell('n', '>CX', 'H', false, 'iHCiH!B');
        Cell('n', '>CX', '', true, 'iH+Ci+H-X-ni+.');
        Cell('n', '>CW', 'H', false, 'iHCiH!B');
        Cell('n', '>CW', '', true, 'iH+Ci+H-W-ni+.');
        Cell('n', '>CS', 'H', false, 'iHCirSn.');
        Cell('n', '>CS', '', true, 'iH+Ci+rS+ni+.');
        Cell('n', '>Cs', 'H', false, 'iHCir+sn.');
        Cell('n', '>Cs', '', true, 'iH+Ci+r+s+ni+.');
        Cell('n', '>Cq', 'H', false, 'iHCiH!B');
        Cell('n', '>Cq', '', true, 'iH+Ci+H+q+ni+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_f_1()
    begin
        Cell('f', 'o', 'H', false, 'iHHwof.');
        Cell('f', 'o', '', true, 'iH-H-oi+fi+.');
        Cell('f', 'U', 'H', false, 'iHHwUf.');
        Cell('f', 'U', '', true, 'iH-H-U-fi+.');
        Cell('f', 'X', 'H', false, 'iHHwXf.');
        Cell('f', 'X', '', true, 'iH-H-X-fi+.');
        Cell('f', 'W', 'H', false, 'iHHwWf.');
        Cell('f', 'W', '', true, 'iH-H-W-fi+.');
        Cell('f', 'S', 'H', false, 'iHrSf.');
        Cell('f', 'S', '', true, 'iH-rS-fi+.');
        Cell('f', 's', 'H', false, 'iHr+sf.');
        Cell('f', 's', '', true, 'iH-r+s-fi+.');
        Cell('f', 'q', 'H', false, 'iHH!B');
        Cell('f', 'q', '', true, 'iH-H+q+fi+.');
        Cell('f', '1o', 'H', false, 'iH1H!B');
        Cell('f', '1o', '', true, 'iH-1+H+oi+fi+.');
        Cell('f', '1U', 'H', false, 'iH1H!B');
        Cell('f', '1U', '', true, 'iH-1+H+U+fi+.');
        Cell('f', '1X', 'H', false, 'iH1HwXf.');
        Cell('f', '1X', '', true, 'iH-1+H-X-fi+.');
        Cell('f', '1W', 'H', false, 'iH1HwWf.');
        Cell('f', '1W', '', true, 'iH-1+H-W-fi+.');
        Cell('f', '1S', 'H', false, 'iH1rSf.');
        Cell('f', '1S', '', true, 'iH-1+rS+fi+.');
        Cell('f', '1s', 'H', false, 'iH1r+sf.');
        Cell('f', '1s', '', true, 'iH-1+r+s+fi+.');
        Cell('f', '1q', 'H', false, 'iH1H!B');
        Cell('f', '1q', '', true, 'iH-1+H+q+fi+.');
        Cell('f', '0o', 'H', false, 'iH0Hwof.');
        Cell('f', '0o', '', true, 'iH-0-H-oi+fi+.');
        Cell('f', '0U', 'H', false, 'iH0HwUf.');
        Cell('f', '0U', '', true, 'iH-0-H-U-fi+.');
        Cell('f', '0X', 'H', false, 'iH0HwXf.');
        Cell('f', '0X', '', true, 'iH-0-H-X-fi+.');
        Cell('f', '0W', 'H', false, 'iH0HwWf.');
        Cell('f', '0W', '', true, 'iH-0-H-W-fi+.');
        Cell('f', '0S', 'H', false, 'iH0rSf.');
        Cell('f', '0S', '', true, 'iH-0-rS-fi+.');
        Cell('f', '0s', 'H', false, 'iH0r+sf.');
        Cell('f', '0s', '', true, 'iH-0-r+s-fi+.');
        Cell('f', '0q', 'H', false, 'iH0H!B');
        Cell('f', '0q', '', true, 'iH-0-H+q+fi+.');
        Cell('f', 'Xo', 'H', false, 'iHHXHwof.');
        Cell('f', 'Xo', '', true, 'iH-H-X-H-oi+fi+.');
        Cell('f', 'XU', 'H', false, 'iHHXHwUf.');
        Cell('f', 'XU', '', true, 'iH-H-X-H-U-fi+.');
        Cell('f', 'XX', 'H', false, 'iHHXHwXf.');
        Cell('f', 'XX', '', true, 'iH-H-X-H-X-fi+.');
        Cell('f', 'XW', 'H', false, 'iHHXHwWf.');
        Cell('f', 'XW', '', true, 'iH-H-X-H-W-fi+.');
        Cell('f', 'XS', 'H', false, 'iHHXrSf.');
        Cell('f', 'XS', '', true, 'iH-H-X-rS-fi+.');
        Cell('f', 'Xs', 'H', false, 'iHHXr+sf.');
        Cell('f', 'Xs', '', true, 'iH-H-X-r+s-fi+.');
        Cell('f', 'Xq', 'H', false, 'iHHXH!B');
        Cell('f', 'Xq', '', true, 'iH-H-X-H+q+fi+.');
        Cell('f', 'Wo', 'H', false, 'iHHWHwof.');
        Cell('f', 'Wo', '', true, 'iH-H-W-H-oi+fi+.');
        Cell('f', 'WU', 'H', false, 'iHHWHwUf.');
        Cell('f', 'WU', '', true, 'iH-H-W-H-U-fi+.');
        Cell('f', 'WX', 'H', false, 'iHHWHwXf.');
        Cell('f', 'WX', '', true, 'iH-H-W-H-X-fi+.');
        Cell('f', 'WW', 'H', false, 'iHHWHwWf.');
        Cell('f', 'WW', '', true, 'iH-H-W-H-W-fi+.');
        Cell('f', 'WS', 'H', false, 'iHHWrSf.');
        Cell('f', 'WS', '', true, 'iH-H-W-rS-fi+.');
        Cell('f', 'Ws', 'H', false, 'iHHWr+sf.');
        Cell('f', 'Ws', '', true, 'iH-H-W-r+s-fi+.');
        Cell('f', 'Wq', 'H', false, 'iHHWH!B');
        Cell('f', 'Wq', '', true, 'iH-H-W-H+q+fi+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_f_2()
    begin
        Cell('f', 'So', 'H', false, 'iHrSHwof.');
        Cell('f', 'So', '', true, 'iH-rS-H-oi+fi+.');
        Cell('f', 'SU', 'H', false, 'iHrSHwUf.');
        Cell('f', 'SU', '', true, 'iH-rS-H-U-fi+.');
        Cell('f', 'SX', 'H', false, 'iHrSHwXf.');
        Cell('f', 'SX', '', true, 'iH-rS-H-X-fi+.');
        Cell('f', 'SW', 'H', false, 'iHrSHwWf.');
        Cell('f', 'SW', '', true, 'iH-rS-H-W-fi+.');
        Cell('f', 'SS', 'H', false, 'iHrS!R');
        Cell('f', 'SS', '', true, 'iH-rS-!Ri+');
        Cell('f', 'Ss', 'H', false, 'iHrS-sf.');
        Cell('f', 'Ss', '', true, 'iH-rS--s-fi+.');
        Cell('f', 'Sq', 'H', false, 'iHrSH!B');
        Cell('f', 'Sq', '', true, 'iH-rS-H+q+fi+.');
        Cell('f', 'qo', 'H', false, 'iHHqH!B');
        Cell('f', 'qo', '', true, 'iH-H+q+H+oi+fi+.');
        Cell('f', 'qU', 'H', false, 'iHHqH!B');
        Cell('f', 'qU', '', true, 'iH-H+q+H+U+fi+.');
        Cell('f', 'qX', 'H', false, 'iHHqHwXf.');
        Cell('f', 'qX', '', true, 'iH-H+q+H-X-fi+.');
        Cell('f', 'qW', 'H', false, 'iHHqHwWf.');
        Cell('f', 'qW', '', true, 'iH-H+q+H-W-fi+.');
        Cell('f', 'qS', 'H', false, 'iHHqrSf.');
        Cell('f', 'qS', '', true, 'iH-H+q+rS+fi+.');
        Cell('f', 'qs', 'H', false, 'iHHqr+sf.');
        Cell('f', 'qs', '', true, 'iH-H+q+r+s+fi+.');
        Cell('f', 'qq', 'H', false, 'iHHqH!B');
        Cell('f', 'qq', '', true, 'iH-H+q+H+q+fi+.');
        Cell('f', 'oo', 'H', false, 'iHHoiH!B');
        Cell('f', 'oo', '', true, 'iH-H-oi+H+oi+fi+.');
        Cell('f', 'oU', 'H', false, 'iHHoiH!B');
        Cell('f', 'oU', '', true, 'iH-H-oi+H+U+fi+.');
        Cell('f', 'oX', 'H', false, 'iHHoiHwXf.');
        Cell('f', 'oX', '', true, 'iH-H-oi+H-X-fi+.');
        Cell('f', 'oW', 'H', false, 'iHHoiHwWf.');
        Cell('f', 'oW', '', true, 'iH-H-oi+H-W-fi+.');
        Cell('f', 'oS', 'H', false, 'iHHoirSf.');
        Cell('f', 'oS', '', true, 'iH-H-oi+rS+fi+.');
        Cell('f', 'os', 'H', false, 'iHHoir+sf.');
        Cell('f', 'os', '', true, 'iH-H-oi+r+s+fi+.');
        Cell('f', 'oq', 'H', false, 'iHHoiH!B');
        Cell('f', 'oq', '', true, 'iH-H-oi+H+q+fi+.');
        Cell('f', 'Uo', 'H', false, 'iHHUHwof.');
        Cell('f', 'Uo', '', true, 'iH-H-U-H-oi+fi+.');
        Cell('f', 'UU', 'H', false, 'iHHUHwUf.');
        Cell('f', 'UU', '', true, 'iH-H-U-H-U-fi+.');
        Cell('f', 'UX', 'H', false, 'iHHUHwXf.');
        Cell('f', 'UX', '', true, 'iH-H-U-H-X-fi+.');
        Cell('f', 'UW', 'H', false, 'iHHUHwWf.');
        Cell('f', 'UW', '', true, 'iH-H-U-H-W-fi+.');
        Cell('f', 'US', 'H', false, 'iHHUrSf.');
        Cell('f', 'US', '', true, 'iH-H-U-rS-fi+.');
        Cell('f', 'Us', 'H', false, 'iHHUr+sf.');
        Cell('f', 'Us', '', true, 'iH-H-U-r+s-fi+.');
        Cell('f', 'Uq', 'H', false, 'iHHUH!B');
        Cell('f', 'Uq', '', true, 'iH-H-U-H+q+fi+.');
        Cell('f', 'Co', 'H', false, 'iHCiH!B');
        Cell('f', 'Co', '', true, 'iH-Ci+H+oi+fi+.');
        Cell('f', 'CU', 'H', false, 'iHCiH!B');
        Cell('f', 'CU', '', true, 'iH-Ci+H+U+fi+.');
        Cell('f', 'CX', 'H', false, 'iHCiHwXf.');
        Cell('f', 'CX', '', true, 'iH-Ci+H-X-fi+.');
        Cell('f', 'CW', 'H', false, 'iHCiHwWf.');
        Cell('f', 'CW', '', true, 'iH-Ci+H-W-fi+.');
        Cell('f', 'CS', 'H', false, 'iHCirSf.');
        Cell('f', 'CS', '', true, 'iH-Ci+rS+fi+.');
        Cell('f', 'Cs', 'H', false, 'iHCir+sf.');
        Cell('f', 'Cs', '', true, 'iH-Ci+r+s+fi+.');
        Cell('f', 'Cq', 'H', false, 'iHCiH!B');
        Cell('f', 'Cq', '', true, 'iH-Ci+H+q+fi+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_f_1()
    begin
        Cell('f', '>o', 'H', false, 'iHiH!B');
        Cell('f', '>o', '', true, 'iH-iH+oi+fi+.');
        Cell('f', '>U', 'H', false, 'iHiH!B');
        Cell('f', '>U', '', true, 'iH-iH+U+fi+.');
        Cell('f', '>X', 'H', false, 'iHiHwXf.');
        Cell('f', '>X', '', true, 'iH-iH-X-fi+.');
        Cell('f', '>W', 'H', false, 'iHiHwWf.');
        Cell('f', '>W', '', true, 'iH-iH-W-fi+.');
        Cell('f', '>S', 'H', false, 'iHirSf.');
        Cell('f', '>S', '', true, 'iH-irS+fi+.');
        Cell('f', '>s', 'H', false, 'iHir+sf.');
        Cell('f', '>s', '', true, 'iH-ir+s+fi+.');
        Cell('f', '>q', 'H', false, 'iHiH!B');
        Cell('f', '>q', '', true, 'iH-iH+q+fi+.');
        Cell('f', '>1o', 'H', false, 'iHi1H!B');
        Cell('f', '>1o', '', true, 'iH-i1+H+oi+fi+.');
        Cell('f', '>1U', 'H', false, 'iHi1H!B');
        Cell('f', '>1U', '', true, 'iH-i1+H+U+fi+.');
        Cell('f', '>1X', 'H', false, 'iHi1HwXf.');
        Cell('f', '>1X', '', true, 'iH-i1+H-X-fi+.');
        Cell('f', '>1W', 'H', false, 'iHi1HwWf.');
        Cell('f', '>1W', '', true, 'iH-i1+H-W-fi+.');
        Cell('f', '>1S', 'H', false, 'iHi1rSf.');
        Cell('f', '>1S', '', true, 'iH-i1+rS+fi+.');
        Cell('f', '>1s', 'H', false, 'iHi1r+sf.');
        Cell('f', '>1s', '', true, 'iH-i1+r+s+fi+.');
        Cell('f', '>1q', 'H', false, 'iHi1H!B');
        Cell('f', '>1q', '', true, 'iH-i1+H+q+fi+.');
        Cell('f', '>0o', 'H', false, 'iHi0Hwof.');
        Cell('f', '>0o', '', true, 'iH-i0-H-oi+fi+.');
        Cell('f', '>0U', 'H', false, 'iHi0HwUf.');
        Cell('f', '>0U', '', true, 'iH-i0-H-U-fi+.');
        Cell('f', '>0X', 'H', false, 'iHi0HwXf.');
        Cell('f', '>0X', '', true, 'iH-i0-H-X-fi+.');
        Cell('f', '>0W', 'H', false, 'iHi0HwWf.');
        Cell('f', '>0W', '', true, 'iH-i0-H-W-fi+.');
        Cell('f', '>0S', 'H', false, 'iHi0rSf.');
        Cell('f', '>0S', '', true, 'iH-i0-rS-fi+.');
        Cell('f', '>0s', 'H', false, 'iHi0r+sf.');
        Cell('f', '>0s', '', true, 'iH-i0-r+s-fi+.');
        Cell('f', '>0q', 'H', false, 'iHi0H!B');
        Cell('f', '>0q', '', true, 'iH-i0-H+q+fi+.');
        Cell('f', '>Xo', 'H', false, 'iHiHXHwof.');
        Cell('f', '>Xo', '', true, 'iH-iH-X-H-oi+fi+.');
        Cell('f', '>XU', 'H', false, 'iHiHXHwUf.');
        Cell('f', '>XU', '', true, 'iH-iH-X-H-U-fi+.');
        Cell('f', '>XX', 'H', false, 'iHiHXHwXf.');
        Cell('f', '>XX', '', true, 'iH-iH-X-H-X-fi+.');
        Cell('f', '>XW', 'H', false, 'iHiHXHwWf.');
        Cell('f', '>XW', '', true, 'iH-iH-X-H-W-fi+.');
        Cell('f', '>XS', 'H', false, 'iHiHXrSf.');
        Cell('f', '>XS', '', true, 'iH-iH-X-rS-fi+.');
        Cell('f', '>Xs', 'H', false, 'iHiHXr+sf.');
        Cell('f', '>Xs', '', true, 'iH-iH-X-r+s-fi+.');
        Cell('f', '>Xq', 'H', false, 'iHiHXH!B');
        Cell('f', '>Xq', '', true, 'iH-iH-X-H+q+fi+.');
        Cell('f', '>Wo', 'H', false, 'iHiHWHwof.');
        Cell('f', '>Wo', '', true, 'iH-iH-W-H-oi+fi+.');
        Cell('f', '>WU', 'H', false, 'iHiHWHwUf.');
        Cell('f', '>WU', '', true, 'iH-iH-W-H-U-fi+.');
        Cell('f', '>WX', 'H', false, 'iHiHWHwXf.');
        Cell('f', '>WX', '', true, 'iH-iH-W-H-X-fi+.');
        Cell('f', '>WW', 'H', false, 'iHiHWHwWf.');
        Cell('f', '>WW', '', true, 'iH-iH-W-H-W-fi+.');
        Cell('f', '>WS', 'H', false, 'iHiHWrSf.');
        Cell('f', '>WS', '', true, 'iH-iH-W-rS-fi+.');
        Cell('f', '>Ws', 'H', false, 'iHiHWr+sf.');
        Cell('f', '>Ws', '', true, 'iH-iH-W-r+s-fi+.');
        Cell('f', '>Wq', 'H', false, 'iHiHWH!B');
        Cell('f', '>Wq', '', true, 'iH-iH-W-H+q+fi+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_f_2()
    begin
        Cell('f', '>So', 'H', false, 'iHirSH!B');
        Cell('f', '>So', '', true, 'iH-irS+H+oi+fi+.');
        Cell('f', '>SU', 'H', false, 'iHirSH!B');
        Cell('f', '>SU', '', true, 'iH-irS+H+U+fi+.');
        Cell('f', '>SX', 'H', false, 'iHirSHwXf.');
        Cell('f', '>SX', '', true, 'iH-irS+H-X-fi+.');
        Cell('f', '>SW', 'H', false, 'iHirSHwWf.');
        Cell('f', '>SW', '', true, 'iH-irS+H-W-fi+.');
        Cell('f', '>SS', 'H', false, 'iHirS!R');
        Cell('f', '>SS', '', true, 'iH-irS+!Ri+');
        Cell('f', '>Ss', 'H', false, 'iHirS-sf.');
        Cell('f', '>Ss', '', true, 'iH-irS+-s+fi+.');
        Cell('f', '>Sq', 'H', false, 'iHirSH!B');
        Cell('f', '>Sq', '', true, 'iH-irS+H+q+fi+.');
        Cell('f', '>qo', 'H', false, 'iHiHqH!B');
        Cell('f', '>qo', '', true, 'iH-iH+q+H+oi+fi+.');
        Cell('f', '>qU', 'H', false, 'iHiHqH!B');
        Cell('f', '>qU', '', true, 'iH-iH+q+H+U+fi+.');
        Cell('f', '>qX', 'H', false, 'iHiHqHwXf.');
        Cell('f', '>qX', '', true, 'iH-iH+q+H-X-fi+.');
        Cell('f', '>qW', 'H', false, 'iHiHqHwWf.');
        Cell('f', '>qW', '', true, 'iH-iH+q+H-W-fi+.');
        Cell('f', '>qS', 'H', false, 'iHiHqrSf.');
        Cell('f', '>qS', '', true, 'iH-iH+q+rS+fi+.');
        Cell('f', '>qs', 'H', false, 'iHiHqr+sf.');
        Cell('f', '>qs', '', true, 'iH-iH+q+r+s+fi+.');
        Cell('f', '>qq', 'H', false, 'iHiHqH!B');
        Cell('f', '>qq', '', true, 'iH-iH+q+H+q+fi+.');
        Cell('f', '>oo', 'H', false, 'iHiHoiH!B');
        Cell('f', '>oo', '', true, 'iH-iH+oi+H+oi+fi+.');
        Cell('f', '>oU', 'H', false, 'iHiHoiH!B');
        Cell('f', '>oU', '', true, 'iH-iH+oi+H+U+fi+.');
        Cell('f', '>oX', 'H', false, 'iHiHoiHwXf.');
        Cell('f', '>oX', '', true, 'iH-iH+oi+H-X-fi+.');
        Cell('f', '>oW', 'H', false, 'iHiHoiHwWf.');
        Cell('f', '>oW', '', true, 'iH-iH+oi+H-W-fi+.');
        Cell('f', '>oS', 'H', false, 'iHiHoirSf.');
        Cell('f', '>oS', '', true, 'iH-iH+oi+rS+fi+.');
        Cell('f', '>os', 'H', false, 'iHiHoir+sf.');
        Cell('f', '>os', '', true, 'iH-iH+oi+r+s+fi+.');
        Cell('f', '>oq', 'H', false, 'iHiHoiH!B');
        Cell('f', '>oq', '', true, 'iH-iH+oi+H+q+fi+.');
        Cell('f', '>Uo', 'H', false, 'iHiHUH!B');
        Cell('f', '>Uo', '', true, 'iH-iH+U+H+oi+fi+.');
        Cell('f', '>UU', 'H', false, 'iHiHUH!B');
        Cell('f', '>UU', '', true, 'iH-iH+U+H+U+fi+.');
        Cell('f', '>UX', 'H', false, 'iHiHUHwXf.');
        Cell('f', '>UX', '', true, 'iH-iH+U+H-X-fi+.');
        Cell('f', '>UW', 'H', false, 'iHiHUHwWf.');
        Cell('f', '>UW', '', true, 'iH-iH+U+H-W-fi+.');
        Cell('f', '>US', 'H', false, 'iHiHUrSf.');
        Cell('f', '>US', '', true, 'iH-iH+U+rS+fi+.');
        Cell('f', '>Us', 'H', false, 'iHiHUr+sf.');
        Cell('f', '>Us', '', true, 'iH-iH+U+r+s+fi+.');
        Cell('f', '>Uq', 'H', false, 'iHiHUH!B');
        Cell('f', '>Uq', '', true, 'iH-iH+U+H+q+fi+.');
        Cell('f', '>Co', 'H', false, 'iHCiH!B');
        Cell('f', '>Co', '', true, 'iH-Ci+H+oi+fi+.');
        Cell('f', '>CU', 'H', false, 'iHCiH!B');
        Cell('f', '>CU', '', true, 'iH-Ci+H+U+fi+.');
        Cell('f', '>CX', 'H', false, 'iHCiHwXf.');
        Cell('f', '>CX', '', true, 'iH-Ci+H-X-fi+.');
        Cell('f', '>CW', 'H', false, 'iHCiHwWf.');
        Cell('f', '>CW', '', true, 'iH-Ci+H-W-fi+.');
        Cell('f', '>CS', 'H', false, 'iHCirSf.');
        Cell('f', '>CS', '', true, 'iH-Ci+rS+fi+.');
        Cell('f', '>Cs', 'H', false, 'iHCir+sf.');
        Cell('f', '>Cs', '', true, 'iH-Ci+r+s+fi+.');
        Cell('f', '>Cq', 'H', false, 'iHCiH!B');
        Cell('f', '>Cq', '', true, 'iH-Ci+H+q+fi+.');
        Check();
    end;

    local procedure Cell(TestPlan: Text; HandlerPlan: Text; Arm: Text; Getter: Boolean; Expected: Text)
    var
        V: Report "RHS Bare";
        Row: Record "RHS Row";
        Target: Record "RHS Target" temporary;
        OutStr: OutStream;
        Step: Text[1];
        I: Integer;
        Got: Text;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        Target.Data.CreateOutStream(OutStr);
        Log.Set(HandlerPlan, Arm, Getter);
        I := 1;
        repeat
            asserterror
            begin
                while I <= StrLen(TestPlan) do begin
                    Step := CopyStr(TestPlan, I, 1);
                    I += 1;
                    if I > StrLen(TestPlan) then
                        Log.LastStep('T');
                    case Step of
                        '1': V.UseRequestPage(true);
                        '0': V.UseRequestPage(false);
                        'X': V.Execute('');
                        'W': V.Print('');
                        'S': V.SaveAs('', ReportFormat::Xml, OutStr);
                        's': Log.Flag(V.SaveAs('', ReportFormat::Xml, OutStr));
                        'q': Log.Add(V.RunRequestPage());
                        'o': V.Run();
                        'U': V.RunModal();
                        'C': Clear(V);
                        'n': Report.RunModal(Report::"RHS Bare");
                        'f': Report.RunModal(Report::"RHS Bare", false, false);
                        't': Report.RunModal(Report::"RHS Bare", true, false);
                        'r': Report.Run(Report::"RHS Bare");
                        'g': Report.Run(Report::"RHS Bare", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Bare"));
                    end;
                    Log.Add(Step);
                    if Log.Getter() then
                        Log.Flag(V.UseRequestPage());
                end;
                Error('end');
            end;
            Log.Ended();
            if Getter and (GetLastErrorText() <> 'end') then
                Log.Flag(V.UseRequestPage());
        until I > StrLen(TestPlan);
        Got := Log.Take();
        if Got = Expected then
            Every.Append('|=')
        else begin
            Every.Append('|' + Got);
            Bad := true;
        end;
    end;

    local procedure Check()
    var
        Cells: Text;
        Failed: Boolean;
    begin
        Log.SetQuiet();
        Report.RunModal(Report::"RHS Bare");
        Cells := Every.ToText();
        Failed := Bad;
        Every.Clear();
        Bad := false;
        if Failed then
            Error('%1', 'cells ' + Cells);
    end;

    [ReportHandler]
    procedure Handler(var Rep: Report "RHS Bare")
    var
        Mine: Report "RHS Bare";
        Row: Record "RHS Row";
        Target: Record "RHS Target" temporary;
        OutStr: OutStream;
        Plan: Text;
        Step: Text[1];
        I: Integer;
        N: Integer;
        OnMine: Boolean;
    begin
        if Log.Quiet() then
            exit;
        N := Log.NextCall();
        Log.Add('H');
        if Log.Getter() then
            Log.Flag(Rep.UseRequestPage());
        Plan := Log.GetPlan();
        if (N > 1) or (Plan = '') then begin
            if Log.Armed() then begin
                Row.Id := 100 + N;
                Row.Insert();
                Log.Add('w');
            end;
            exit;
        end;
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do begin
            Step := CopyStr(Plan, I, 1);
            if I = StrLen(Plan) then
                Log.LastStep('H');
            if Step = '>' then
                OnMine := true
            else
                if OnMine then begin
                    case Step of
                        '1': Mine.UseRequestPage(true);
                        '0': Mine.UseRequestPage(false);
                        'X': Mine.Execute('');
                        'W': Mine.Print('');
                        'S': Mine.SaveAs('', ReportFormat::Xml, OutStr);
                        's': Log.Flag(Mine.SaveAs('', ReportFormat::Xml, OutStr));
                        'q': Log.Add(Mine.RunRequestPage());
                        'o': Mine.Run();
                        'U': Mine.RunModal();
                        'C': Clear(Mine);
                        'n': Report.RunModal(Report::"RHS Bare");
                        'f': Report.RunModal(Report::"RHS Bare", false, false);
                        't': Report.RunModal(Report::"RHS Bare", true, false);
                        'r': Report.Run(Report::"RHS Bare");
                        'g': Report.Run(Report::"RHS Bare", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Bare"));
                    end;
                    Log.Add(Step);
                    if Log.Getter() then
                        Log.Flag(Mine.UseRequestPage());
                end else begin
                    case Step of
                        '1': Rep.UseRequestPage(true);
                        '0': Rep.UseRequestPage(false);
                        'X': Rep.Execute('');
                        'W': Rep.Print('');
                        'S': Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        's': Log.Flag(Rep.SaveAs('', ReportFormat::Xml, OutStr));
                        'q': Log.Add(Rep.RunRequestPage());
                        'o': Rep.Run();
                        'U': Rep.RunModal();
                        'C': Clear(Rep);
                        'n': Report.RunModal(Report::"RHS Bare");
                        'f': Report.RunModal(Report::"RHS Bare", false, false);
                        't': Report.RunModal(Report::"RHS Bare", true, false);
                        'r': Report.Run(Report::"RHS Bare");
                        'g': Report.Run(Report::"RHS Bare", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Bare"));
                    end;
                    Log.Add(Step);
                    if Log.Getter() then
                        Log.Flag(Rep.UseRequestPage());
                end;
        end;
    end;

    var
        Log: Codeunit "RHS Log Bare";
        Every: TextBuilder;
        Bad: Boolean;
}
