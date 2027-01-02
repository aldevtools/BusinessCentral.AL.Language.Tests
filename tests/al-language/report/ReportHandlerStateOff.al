// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: what calls on one report variable do with a [ReportHandler] bound is what is under test
// Fixtures used: tables 95292 and 95293 of ReportHandlerStatePage.al; own report 95024 and codeunit 95293
// State table of one report variable, a dataset report with a request page and UseRequestPage = false. A test holds many cells. A cell is a plan of steps of the
// test, a plan of steps of the handler, and whether the handler or the test inserts a row afterwards.
// Steps: 1 0 UseRequestPage(true/false), X Execute, W Print, S SaveAs (answer not used), s SaveAs (answer used),
// q RunRequestPage, o Run, U RunModal, C Clear, each on the variable; static: n RunModal(id), f RunModal(id,false,false),
// t RunModal(id,true,false), r Run(id), g Run(id,false,false), Q RunRequestPage(id). In a handler plan > switches from
// the handed variable to a second variable of the handler.
// Log tokens: i OnInitReport, p request page OnInit, O OnOpenPage, r OnPreReport, H handler call, w the handler
// inserted, + and - the UseRequestPage() getter, !B "a transaction must be started", !R "has been run", . end.
// Every log is what BC 28.5 wrote.
// BC versions: 27, 28, 29

codeunit 95293 "RHS Log Off"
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

report 95024 "RHS Off"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RHS Row")
        {
            column(Id_Row; Id) { }
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('p');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('O');
        end;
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
        Log: Codeunit "RHS Log Off";
}

codeunit 95297 "RHS Off State Tests"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test_1()
    begin
        Cell('o', '', 'T', false, 'ipHwo.');
        Cell('o', '', '', true, 'ipH-oip-.');
        Cell('U', '', 'T', false, 'ipHwU.');
        Cell('U', '', '', true, 'ipH-U-.');
        Cell('X', '', 'T', false, 'ipHwX.');
        Cell('X', '', '', true, 'ipH-X-.');
        Cell('W', '', 'T', false, 'ipHwW.');
        Cell('W', '', '', true, 'ipH-W-.');
        Cell('S', '', 'T', false, 'iprS.');
        Cell('S', '', '', true, 'iprS-.');
        Cell('s', '', 'T', false, 'ipr+s.');
        Cell('s', '', '', true, 'ipr+s-.');
        Cell('q', '', 'T', false, 'ipH!B');
        Cell('q', '', '', true, 'ipH+q+.');
        Cell('1o', '', 'T', false, 'ip1H!B');
        Cell('1o', '', '', true, 'ip1+H+oip-.');
        Cell('1U', '', 'T', false, 'ip1H!B');
        Cell('1U', '', '', true, 'ip1+H+U+.');
        Cell('1X', '', 'T', false, 'ip1HwX.');
        Cell('1X', '', '', true, 'ip1+H-X-.');
        Cell('1W', '', 'T', false, 'ip1HwW.');
        Cell('1W', '', '', true, 'ip1+H-W-.');
        Cell('1S', '', 'T', false, 'ip1rS.');
        Cell('1S', '', '', true, 'ip1+rS+.');
        Cell('1s', '', 'T', false, 'ip1r+s.');
        Cell('1s', '', '', true, 'ip1+r+s+.');
        Cell('1q', '', 'T', false, 'ip1H!B');
        Cell('1q', '', '', true, 'ip1+H+q+.');
        Cell('0o', '', 'T', false, 'ip0Hwo.');
        Cell('0o', '', '', true, 'ip0-H-oip-.');
        Cell('0U', '', 'T', false, 'ip0HwU.');
        Cell('0U', '', '', true, 'ip0-H-U-.');
        Cell('0X', '', 'T', false, 'ip0HwX.');
        Cell('0X', '', '', true, 'ip0-H-X-.');
        Cell('0W', '', 'T', false, 'ip0HwW.');
        Cell('0W', '', '', true, 'ip0-H-W-.');
        Cell('0S', '', 'T', false, 'ip0rS.');
        Cell('0S', '', '', true, 'ip0-rS-.');
        Cell('0s', '', 'T', false, 'ip0r+s.');
        Cell('0s', '', '', true, 'ip0-r+s-.');
        Cell('0q', '', 'T', false, 'ip0H!B');
        Cell('0q', '', '', true, 'ip0-H+q+.');
        Cell('Xo', '', 'T', false, 'ipHXHwo.');
        Cell('Xo', '', '', true, 'ipH-X-H-oip-.');
        Cell('XU', '', 'T', false, 'ipHXHwU.');
        Cell('XU', '', '', true, 'ipH-X-H-U-.');
        Cell('XX', '', 'T', false, 'ipHXHwX.');
        Cell('XX', '', '', true, 'ipH-X-H-X-.');
        Cell('XW', '', 'T', false, 'ipHXHwW.');
        Cell('XW', '', '', true, 'ipH-X-H-W-.');
        Cell('XS', '', 'T', false, 'ipHXrS.');
        Cell('XS', '', '', true, 'ipH-X-rS-.');
        Cell('Xs', '', 'T', false, 'ipHXr+s.');
        Cell('Xs', '', '', true, 'ipH-X-r+s-.');
        Cell('Xq', '', 'T', false, 'ipHXH!B');
        Cell('Xq', '', '', true, 'ipH-X-H+q+.');
        Cell('Wo', '', 'T', false, 'ipHWHwo.');
        Cell('Wo', '', '', true, 'ipH-W-H-oip-.');
        Cell('WU', '', 'T', false, 'ipHWHwU.');
        Cell('WU', '', '', true, 'ipH-W-H-U-.');
        Cell('WX', '', 'T', false, 'ipHWHwX.');
        Cell('WX', '', '', true, 'ipH-W-H-X-.');
        Cell('WW', '', 'T', false, 'ipHWHwW.');
        Cell('WW', '', '', true, 'ipH-W-H-W-.');
        Cell('WS', '', 'T', false, 'ipHWrS.');
        Cell('WS', '', '', true, 'ipH-W-rS-.');
        Cell('Ws', '', 'T', false, 'ipHWr+s.');
        Cell('Ws', '', '', true, 'ipH-W-r+s-.');
        Cell('Wq', '', 'T', false, 'ipHWH!B');
        Cell('Wq', '', '', true, 'ipH-W-H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test_2()
    begin
        Cell('So', '', 'T', false, 'iprSHwo.');
        Cell('So', '', '', true, 'iprS-H-oip-.');
        Cell('SU', '', 'T', false, 'iprSHwU.');
        Cell('SU', '', '', true, 'iprS-H-U-.');
        Cell('SX', '', 'T', false, 'iprSHwX.');
        Cell('SX', '', '', true, 'iprS-H-X-.');
        Cell('SW', '', 'T', false, 'iprSHwW.');
        Cell('SW', '', '', true, 'iprS-H-W-.');
        Cell('SS', '', 'T', false, 'iprS!R');
        Cell('SS', '', '', true, 'iprS-!R-');
        Cell('Ss', '', 'T', false, 'iprS-s.');
        Cell('Ss', '', '', true, 'iprS--s-.');
        Cell('Sq', '', 'T', false, 'iprSH!B');
        Cell('Sq', '', '', true, 'iprS-H+q+.');
        Cell('qo', '', 'T', false, 'ipHqH!B');
        Cell('qo', '', '', true, 'ipH+q+H+oip-.');
        Cell('qU', '', 'T', false, 'ipHqH!B');
        Cell('qU', '', '', true, 'ipH+q+H+U+.');
        Cell('qX', '', 'T', false, 'ipHqHwX.');
        Cell('qX', '', '', true, 'ipH+q+H-X-.');
        Cell('qW', '', 'T', false, 'ipHqHwW.');
        Cell('qW', '', '', true, 'ipH+q+H-W-.');
        Cell('qS', '', 'T', false, 'ipHqrS.');
        Cell('qS', '', '', true, 'ipH+q+rS+.');
        Cell('qs', '', 'T', false, 'ipHqr+s.');
        Cell('qs', '', '', true, 'ipH+q+r+s+.');
        Cell('qq', '', 'T', false, 'ipHqH!B');
        Cell('qq', '', '', true, 'ipH+q+H+q+.');
        Cell('oo', '', 'T', false, 'ipHoipHwo.');
        Cell('oo', '', '', true, 'ipH-oip-H-oip-.');
        Cell('oU', '', 'T', false, 'ipHoipHwU.');
        Cell('oU', '', '', true, 'ipH-oip-H-U-.');
        Cell('oX', '', 'T', false, 'ipHoipHwX.');
        Cell('oX', '', '', true, 'ipH-oip-H-X-.');
        Cell('oW', '', 'T', false, 'ipHoipHwW.');
        Cell('oW', '', '', true, 'ipH-oip-H-W-.');
        Cell('oS', '', 'T', false, 'ipHoiprS.');
        Cell('oS', '', '', true, 'ipH-oip-rS-.');
        Cell('os', '', 'T', false, 'ipHoipr+s.');
        Cell('os', '', '', true, 'ipH-oip-r+s-.');
        Cell('oq', '', 'T', false, 'ipHoipH!B');
        Cell('oq', '', '', true, 'ipH-oip-H+q+.');
        Cell('Uo', '', 'T', false, 'ipHUHwo.');
        Cell('Uo', '', '', true, 'ipH-U-H-oip-.');
        Cell('UU', '', 'T', false, 'ipHUHwU.');
        Cell('UU', '', '', true, 'ipH-U-H-U-.');
        Cell('UX', '', 'T', false, 'ipHUHwX.');
        Cell('UX', '', '', true, 'ipH-U-H-X-.');
        Cell('UW', '', 'T', false, 'ipHUHwW.');
        Cell('UW', '', '', true, 'ipH-U-H-W-.');
        Cell('US', '', 'T', false, 'ipHUrS.');
        Cell('US', '', '', true, 'ipH-U-rS-.');
        Cell('Us', '', 'T', false, 'ipHUr+s.');
        Cell('Us', '', '', true, 'ipH-U-r+s-.');
        Cell('Uq', '', 'T', false, 'ipHUH!B');
        Cell('Uq', '', '', true, 'ipH-U-H+q+.');
        Cell('Co', '', 'T', false, 'CipHwo.');
        Cell('Co', '', '', true, 'Cip-H-oip-.');
        Cell('CU', '', 'T', false, 'CipHwU.');
        Cell('CU', '', '', true, 'Cip-H-U-.');
        Cell('CX', '', 'T', false, 'CipHwX.');
        Cell('CX', '', '', true, 'Cip-H-X-.');
        Cell('CW', '', 'T', false, 'CipHwW.');
        Cell('CW', '', '', true, 'Cip-H-W-.');
        Cell('CS', '', 'T', false, 'CiprS.');
        Cell('CS', '', '', true, 'Cip-rS-.');
        Cell('Cs', '', 'T', false, 'Cipr+s.');
        Cell('Cs', '', '', true, 'Cip-r+s-.');
        Cell('Cq', '', 'T', false, 'CipH!B');
        Cell('Cq', '', '', true, 'Cip-H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_n_1()
    begin
        Cell('n', 'o', 'H', false, 'ipHHwon.');
        Cell('n', 'o', '', true, 'ipH-H-oip-nip-.');
        Cell('n', 'U', 'H', false, 'ipHHwUn.');
        Cell('n', 'U', '', true, 'ipH-H-U-nip-.');
        Cell('n', 'X', 'H', false, 'ipHHwXn.');
        Cell('n', 'X', '', true, 'ipH-H-X-nip-.');
        Cell('n', 'W', 'H', false, 'ipHHwWn.');
        Cell('n', 'W', '', true, 'ipH-H-W-nip-.');
        Cell('n', 'S', 'H', false, 'ipHrSn.');
        Cell('n', 'S', '', true, 'ipH-rS-nip-.');
        Cell('n', 's', 'H', false, 'ipHr+sn.');
        Cell('n', 's', '', true, 'ipH-r+s-nip-.');
        Cell('n', 'q', 'H', false, 'ipHH!B');
        Cell('n', 'q', '', true, 'ipH-H+q+nip-.');
        Cell('n', '1o', 'H', false, 'ipH1H!B');
        Cell('n', '1o', '', true, 'ipH-1+H+oip-nip-.');
        Cell('n', '1U', 'H', false, 'ipH1H!B');
        Cell('n', '1U', '', true, 'ipH-1+H+U+nip-.');
        Cell('n', '1X', 'H', false, 'ipH1HwXn.');
        Cell('n', '1X', '', true, 'ipH-1+H-X-nip-.');
        Cell('n', '1W', 'H', false, 'ipH1HwWn.');
        Cell('n', '1W', '', true, 'ipH-1+H-W-nip-.');
        Cell('n', '1S', 'H', false, 'ipH1rSn.');
        Cell('n', '1S', '', true, 'ipH-1+rS+nip-.');
        Cell('n', '1s', 'H', false, 'ipH1r+sn.');
        Cell('n', '1s', '', true, 'ipH-1+r+s+nip-.');
        Cell('n', '1q', 'H', false, 'ipH1H!B');
        Cell('n', '1q', '', true, 'ipH-1+H+q+nip-.');
        Cell('n', '0o', 'H', false, 'ipH0Hwon.');
        Cell('n', '0o', '', true, 'ipH-0-H-oip-nip-.');
        Cell('n', '0U', 'H', false, 'ipH0HwUn.');
        Cell('n', '0U', '', true, 'ipH-0-H-U-nip-.');
        Cell('n', '0X', 'H', false, 'ipH0HwXn.');
        Cell('n', '0X', '', true, 'ipH-0-H-X-nip-.');
        Cell('n', '0W', 'H', false, 'ipH0HwWn.');
        Cell('n', '0W', '', true, 'ipH-0-H-W-nip-.');
        Cell('n', '0S', 'H', false, 'ipH0rSn.');
        Cell('n', '0S', '', true, 'ipH-0-rS-nip-.');
        Cell('n', '0s', 'H', false, 'ipH0r+sn.');
        Cell('n', '0s', '', true, 'ipH-0-r+s-nip-.');
        Cell('n', '0q', 'H', false, 'ipH0H!B');
        Cell('n', '0q', '', true, 'ipH-0-H+q+nip-.');
        Cell('n', 'Xo', 'H', false, 'ipHHXHwon.');
        Cell('n', 'Xo', '', true, 'ipH-H-X-H-oip-nip-.');
        Cell('n', 'XU', 'H', false, 'ipHHXHwUn.');
        Cell('n', 'XU', '', true, 'ipH-H-X-H-U-nip-.');
        Cell('n', 'XX', 'H', false, 'ipHHXHwXn.');
        Cell('n', 'XX', '', true, 'ipH-H-X-H-X-nip-.');
        Cell('n', 'XW', 'H', false, 'ipHHXHwWn.');
        Cell('n', 'XW', '', true, 'ipH-H-X-H-W-nip-.');
        Cell('n', 'XS', 'H', false, 'ipHHXrSn.');
        Cell('n', 'XS', '', true, 'ipH-H-X-rS-nip-.');
        Cell('n', 'Xs', 'H', false, 'ipHHXr+sn.');
        Cell('n', 'Xs', '', true, 'ipH-H-X-r+s-nip-.');
        Cell('n', 'Xq', 'H', false, 'ipHHXH!B');
        Cell('n', 'Xq', '', true, 'ipH-H-X-H+q+nip-.');
        Cell('n', 'Wo', 'H', false, 'ipHHWHwon.');
        Cell('n', 'Wo', '', true, 'ipH-H-W-H-oip-nip-.');
        Cell('n', 'WU', 'H', false, 'ipHHWHwUn.');
        Cell('n', 'WU', '', true, 'ipH-H-W-H-U-nip-.');
        Cell('n', 'WX', 'H', false, 'ipHHWHwXn.');
        Cell('n', 'WX', '', true, 'ipH-H-W-H-X-nip-.');
        Cell('n', 'WW', 'H', false, 'ipHHWHwWn.');
        Cell('n', 'WW', '', true, 'ipH-H-W-H-W-nip-.');
        Cell('n', 'WS', 'H', false, 'ipHHWrSn.');
        Cell('n', 'WS', '', true, 'ipH-H-W-rS-nip-.');
        Cell('n', 'Ws', 'H', false, 'ipHHWr+sn.');
        Cell('n', 'Ws', '', true, 'ipH-H-W-r+s-nip-.');
        Cell('n', 'Wq', 'H', false, 'ipHHWH!B');
        Cell('n', 'Wq', '', true, 'ipH-H-W-H+q+nip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_n_2()
    begin
        Cell('n', 'So', 'H', false, 'ipHrSHwon.');
        Cell('n', 'So', '', true, 'ipH-rS-H-oip-nip-.');
        Cell('n', 'SU', 'H', false, 'ipHrSHwUn.');
        Cell('n', 'SU', '', true, 'ipH-rS-H-U-nip-.');
        Cell('n', 'SX', 'H', false, 'ipHrSHwXn.');
        Cell('n', 'SX', '', true, 'ipH-rS-H-X-nip-.');
        Cell('n', 'SW', 'H', false, 'ipHrSHwWn.');
        Cell('n', 'SW', '', true, 'ipH-rS-H-W-nip-.');
        Cell('n', 'SS', 'H', false, 'ipHrS!R');
        Cell('n', 'SS', '', true, 'ipH-rS-!Rip-');
        Cell('n', 'Ss', 'H', false, 'ipHrS-sn.');
        Cell('n', 'Ss', '', true, 'ipH-rS--s-nip-.');
        Cell('n', 'Sq', 'H', false, 'ipHrSH!B');
        Cell('n', 'Sq', '', true, 'ipH-rS-H+q+nip-.');
        Cell('n', 'qo', 'H', false, 'ipHHqH!B');
        Cell('n', 'qo', '', true, 'ipH-H+q+H+oip-nip-.');
        Cell('n', 'qU', 'H', false, 'ipHHqH!B');
        Cell('n', 'qU', '', true, 'ipH-H+q+H+U+nip-.');
        Cell('n', 'qX', 'H', false, 'ipHHqHwXn.');
        Cell('n', 'qX', '', true, 'ipH-H+q+H-X-nip-.');
        Cell('n', 'qW', 'H', false, 'ipHHqHwWn.');
        Cell('n', 'qW', '', true, 'ipH-H+q+H-W-nip-.');
        Cell('n', 'qS', 'H', false, 'ipHHqrSn.');
        Cell('n', 'qS', '', true, 'ipH-H+q+rS+nip-.');
        Cell('n', 'qs', 'H', false, 'ipHHqr+sn.');
        Cell('n', 'qs', '', true, 'ipH-H+q+r+s+nip-.');
        Cell('n', 'qq', 'H', false, 'ipHHqH!B');
        Cell('n', 'qq', '', true, 'ipH-H+q+H+q+nip-.');
        Cell('n', 'oo', 'H', false, 'ipHHoipHwon.');
        Cell('n', 'oo', '', true, 'ipH-H-oip-H-oip-nip-.');
        Cell('n', 'oU', 'H', false, 'ipHHoipHwUn.');
        Cell('n', 'oU', '', true, 'ipH-H-oip-H-U-nip-.');
        Cell('n', 'oX', 'H', false, 'ipHHoipHwXn.');
        Cell('n', 'oX', '', true, 'ipH-H-oip-H-X-nip-.');
        Cell('n', 'oW', 'H', false, 'ipHHoipHwWn.');
        Cell('n', 'oW', '', true, 'ipH-H-oip-H-W-nip-.');
        Cell('n', 'oS', 'H', false, 'ipHHoiprSn.');
        Cell('n', 'oS', '', true, 'ipH-H-oip-rS-nip-.');
        Cell('n', 'os', 'H', false, 'ipHHoipr+sn.');
        Cell('n', 'os', '', true, 'ipH-H-oip-r+s-nip-.');
        Cell('n', 'oq', 'H', false, 'ipHHoipH!B');
        Cell('n', 'oq', '', true, 'ipH-H-oip-H+q+nip-.');
        Cell('n', 'Uo', 'H', false, 'ipHHUHwon.');
        Cell('n', 'Uo', '', true, 'ipH-H-U-H-oip-nip-.');
        Cell('n', 'UU', 'H', false, 'ipHHUHwUn.');
        Cell('n', 'UU', '', true, 'ipH-H-U-H-U-nip-.');
        Cell('n', 'UX', 'H', false, 'ipHHUHwXn.');
        Cell('n', 'UX', '', true, 'ipH-H-U-H-X-nip-.');
        Cell('n', 'UW', 'H', false, 'ipHHUHwWn.');
        Cell('n', 'UW', '', true, 'ipH-H-U-H-W-nip-.');
        Cell('n', 'US', 'H', false, 'ipHHUrSn.');
        Cell('n', 'US', '', true, 'ipH-H-U-rS-nip-.');
        Cell('n', 'Us', 'H', false, 'ipHHUr+sn.');
        Cell('n', 'Us', '', true, 'ipH-H-U-r+s-nip-.');
        Cell('n', 'Uq', 'H', false, 'ipHHUH!B');
        Cell('n', 'Uq', '', true, 'ipH-H-U-H+q+nip-.');
        Cell('n', 'Co', 'H', false, 'ipHCipHwon.');
        Cell('n', 'Co', '', true, 'ipH-Cip-H-oip-nip-.');
        Cell('n', 'CU', 'H', false, 'ipHCipHwUn.');
        Cell('n', 'CU', '', true, 'ipH-Cip-H-U-nip-.');
        Cell('n', 'CX', 'H', false, 'ipHCipHwXn.');
        Cell('n', 'CX', '', true, 'ipH-Cip-H-X-nip-.');
        Cell('n', 'CW', 'H', false, 'ipHCipHwWn.');
        Cell('n', 'CW', '', true, 'ipH-Cip-H-W-nip-.');
        Cell('n', 'CS', 'H', false, 'ipHCiprSn.');
        Cell('n', 'CS', '', true, 'ipH-Cip-rS-nip-.');
        Cell('n', 'Cs', 'H', false, 'ipHCipr+sn.');
        Cell('n', 'Cs', '', true, 'ipH-Cip-r+s-nip-.');
        Cell('n', 'Cq', 'H', false, 'ipHCipH!B');
        Cell('n', 'Cq', '', true, 'ipH-Cip-H+q+nip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_n_1()
    begin
        Cell('n', '>o', 'H', false, 'ipHipHwon.');
        Cell('n', '>o', '', true, 'ipH-ipH-oip-nip-.');
        Cell('n', '>U', 'H', false, 'ipHipHwUn.');
        Cell('n', '>U', '', true, 'ipH-ipH-U-nip-.');
        Cell('n', '>X', 'H', false, 'ipHipHwXn.');
        Cell('n', '>X', '', true, 'ipH-ipH-X-nip-.');
        Cell('n', '>W', 'H', false, 'ipHipHwWn.');
        Cell('n', '>W', '', true, 'ipH-ipH-W-nip-.');
        Cell('n', '>S', 'H', false, 'ipHiprSn.');
        Cell('n', '>S', '', true, 'ipH-iprS-nip-.');
        Cell('n', '>s', 'H', false, 'ipHipr+sn.');
        Cell('n', '>s', '', true, 'ipH-ipr+s-nip-.');
        Cell('n', '>q', 'H', false, 'ipHipH!B');
        Cell('n', '>q', '', true, 'ipH-ipH+q+nip-.');
        Cell('n', '>1o', 'H', false, 'ipHip1H!B');
        Cell('n', '>1o', '', true, 'ipH-ip1+H+oip-nip-.');
        Cell('n', '>1U', 'H', false, 'ipHip1H!B');
        Cell('n', '>1U', '', true, 'ipH-ip1+H+U+nip-.');
        Cell('n', '>1X', 'H', false, 'ipHip1HwXn.');
        Cell('n', '>1X', '', true, 'ipH-ip1+H-X-nip-.');
        Cell('n', '>1W', 'H', false, 'ipHip1HwWn.');
        Cell('n', '>1W', '', true, 'ipH-ip1+H-W-nip-.');
        Cell('n', '>1S', 'H', false, 'ipHip1rSn.');
        Cell('n', '>1S', '', true, 'ipH-ip1+rS+nip-.');
        Cell('n', '>1s', 'H', false, 'ipHip1r+sn.');
        Cell('n', '>1s', '', true, 'ipH-ip1+r+s+nip-.');
        Cell('n', '>1q', 'H', false, 'ipHip1H!B');
        Cell('n', '>1q', '', true, 'ipH-ip1+H+q+nip-.');
        Cell('n', '>0o', 'H', false, 'ipHip0Hwon.');
        Cell('n', '>0o', '', true, 'ipH-ip0-H-oip-nip-.');
        Cell('n', '>0U', 'H', false, 'ipHip0HwUn.');
        Cell('n', '>0U', '', true, 'ipH-ip0-H-U-nip-.');
        Cell('n', '>0X', 'H', false, 'ipHip0HwXn.');
        Cell('n', '>0X', '', true, 'ipH-ip0-H-X-nip-.');
        Cell('n', '>0W', 'H', false, 'ipHip0HwWn.');
        Cell('n', '>0W', '', true, 'ipH-ip0-H-W-nip-.');
        Cell('n', '>0S', 'H', false, 'ipHip0rSn.');
        Cell('n', '>0S', '', true, 'ipH-ip0-rS-nip-.');
        Cell('n', '>0s', 'H', false, 'ipHip0r+sn.');
        Cell('n', '>0s', '', true, 'ipH-ip0-r+s-nip-.');
        Cell('n', '>0q', 'H', false, 'ipHip0H!B');
        Cell('n', '>0q', '', true, 'ipH-ip0-H+q+nip-.');
        Cell('n', '>Xo', 'H', false, 'ipHipHXHwon.');
        Cell('n', '>Xo', '', true, 'ipH-ipH-X-H-oip-nip-.');
        Cell('n', '>XU', 'H', false, 'ipHipHXHwUn.');
        Cell('n', '>XU', '', true, 'ipH-ipH-X-H-U-nip-.');
        Cell('n', '>XX', 'H', false, 'ipHipHXHwXn.');
        Cell('n', '>XX', '', true, 'ipH-ipH-X-H-X-nip-.');
        Cell('n', '>XW', 'H', false, 'ipHipHXHwWn.');
        Cell('n', '>XW', '', true, 'ipH-ipH-X-H-W-nip-.');
        Cell('n', '>XS', 'H', false, 'ipHipHXrSn.');
        Cell('n', '>XS', '', true, 'ipH-ipH-X-rS-nip-.');
        Cell('n', '>Xs', 'H', false, 'ipHipHXr+sn.');
        Cell('n', '>Xs', '', true, 'ipH-ipH-X-r+s-nip-.');
        Cell('n', '>Xq', 'H', false, 'ipHipHXH!B');
        Cell('n', '>Xq', '', true, 'ipH-ipH-X-H+q+nip-.');
        Cell('n', '>Wo', 'H', false, 'ipHipHWHwon.');
        Cell('n', '>Wo', '', true, 'ipH-ipH-W-H-oip-nip-.');
        Cell('n', '>WU', 'H', false, 'ipHipHWHwUn.');
        Cell('n', '>WU', '', true, 'ipH-ipH-W-H-U-nip-.');
        Cell('n', '>WX', 'H', false, 'ipHipHWHwXn.');
        Cell('n', '>WX', '', true, 'ipH-ipH-W-H-X-nip-.');
        Cell('n', '>WW', 'H', false, 'ipHipHWHwWn.');
        Cell('n', '>WW', '', true, 'ipH-ipH-W-H-W-nip-.');
        Cell('n', '>WS', 'H', false, 'ipHipHWrSn.');
        Cell('n', '>WS', '', true, 'ipH-ipH-W-rS-nip-.');
        Cell('n', '>Ws', 'H', false, 'ipHipHWr+sn.');
        Cell('n', '>Ws', '', true, 'ipH-ipH-W-r+s-nip-.');
        Cell('n', '>Wq', 'H', false, 'ipHipHWH!B');
        Cell('n', '>Wq', '', true, 'ipH-ipH-W-H+q+nip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_n_2()
    begin
        Cell('n', '>So', 'H', false, 'ipHiprSHwon.');
        Cell('n', '>So', '', true, 'ipH-iprS-H-oip-nip-.');
        Cell('n', '>SU', 'H', false, 'ipHiprSHwUn.');
        Cell('n', '>SU', '', true, 'ipH-iprS-H-U-nip-.');
        Cell('n', '>SX', 'H', false, 'ipHiprSHwXn.');
        Cell('n', '>SX', '', true, 'ipH-iprS-H-X-nip-.');
        Cell('n', '>SW', 'H', false, 'ipHiprSHwWn.');
        Cell('n', '>SW', '', true, 'ipH-iprS-H-W-nip-.');
        Cell('n', '>SS', 'H', false, 'ipHiprS!R');
        Cell('n', '>SS', '', true, 'ipH-iprS-!Rip-');
        Cell('n', '>Ss', 'H', false, 'ipHiprS-sn.');
        Cell('n', '>Ss', '', true, 'ipH-iprS--s-nip-.');
        Cell('n', '>Sq', 'H', false, 'ipHiprSH!B');
        Cell('n', '>Sq', '', true, 'ipH-iprS-H+q+nip-.');
        Cell('n', '>qo', 'H', false, 'ipHipHqH!B');
        Cell('n', '>qo', '', true, 'ipH-ipH+q+H+oip-nip-.');
        Cell('n', '>qU', 'H', false, 'ipHipHqH!B');
        Cell('n', '>qU', '', true, 'ipH-ipH+q+H+U+nip-.');
        Cell('n', '>qX', 'H', false, 'ipHipHqHwXn.');
        Cell('n', '>qX', '', true, 'ipH-ipH+q+H-X-nip-.');
        Cell('n', '>qW', 'H', false, 'ipHipHqHwWn.');
        Cell('n', '>qW', '', true, 'ipH-ipH+q+H-W-nip-.');
        Cell('n', '>qS', 'H', false, 'ipHipHqrSn.');
        Cell('n', '>qS', '', true, 'ipH-ipH+q+rS+nip-.');
        Cell('n', '>qs', 'H', false, 'ipHipHqr+sn.');
        Cell('n', '>qs', '', true, 'ipH-ipH+q+r+s+nip-.');
        Cell('n', '>qq', 'H', false, 'ipHipHqH!B');
        Cell('n', '>qq', '', true, 'ipH-ipH+q+H+q+nip-.');
        Cell('n', '>oo', 'H', false, 'ipHipHoipHwon.');
        Cell('n', '>oo', '', true, 'ipH-ipH-oip-H-oip-nip-.');
        Cell('n', '>oU', 'H', false, 'ipHipHoipHwUn.');
        Cell('n', '>oU', '', true, 'ipH-ipH-oip-H-U-nip-.');
        Cell('n', '>oX', 'H', false, 'ipHipHoipHwXn.');
        Cell('n', '>oX', '', true, 'ipH-ipH-oip-H-X-nip-.');
        Cell('n', '>oW', 'H', false, 'ipHipHoipHwWn.');
        Cell('n', '>oW', '', true, 'ipH-ipH-oip-H-W-nip-.');
        Cell('n', '>oS', 'H', false, 'ipHipHoiprSn.');
        Cell('n', '>oS', '', true, 'ipH-ipH-oip-rS-nip-.');
        Cell('n', '>os', 'H', false, 'ipHipHoipr+sn.');
        Cell('n', '>os', '', true, 'ipH-ipH-oip-r+s-nip-.');
        Cell('n', '>oq', 'H', false, 'ipHipHoipH!B');
        Cell('n', '>oq', '', true, 'ipH-ipH-oip-H+q+nip-.');
        Cell('n', '>Uo', 'H', false, 'ipHipHUHwon.');
        Cell('n', '>Uo', '', true, 'ipH-ipH-U-H-oip-nip-.');
        Cell('n', '>UU', 'H', false, 'ipHipHUHwUn.');
        Cell('n', '>UU', '', true, 'ipH-ipH-U-H-U-nip-.');
        Cell('n', '>UX', 'H', false, 'ipHipHUHwXn.');
        Cell('n', '>UX', '', true, 'ipH-ipH-U-H-X-nip-.');
        Cell('n', '>UW', 'H', false, 'ipHipHUHwWn.');
        Cell('n', '>UW', '', true, 'ipH-ipH-U-H-W-nip-.');
        Cell('n', '>US', 'H', false, 'ipHipHUrSn.');
        Cell('n', '>US', '', true, 'ipH-ipH-U-rS-nip-.');
        Cell('n', '>Us', 'H', false, 'ipHipHUr+sn.');
        Cell('n', '>Us', '', true, 'ipH-ipH-U-r+s-nip-.');
        Cell('n', '>Uq', 'H', false, 'ipHipHUH!B');
        Cell('n', '>Uq', '', true, 'ipH-ipH-U-H+q+nip-.');
        Cell('n', '>Co', 'H', false, 'ipHCipHwon.');
        Cell('n', '>Co', '', true, 'ipH-Cip-H-oip-nip-.');
        Cell('n', '>CU', 'H', false, 'ipHCipHwUn.');
        Cell('n', '>CU', '', true, 'ipH-Cip-H-U-nip-.');
        Cell('n', '>CX', 'H', false, 'ipHCipHwXn.');
        Cell('n', '>CX', '', true, 'ipH-Cip-H-X-nip-.');
        Cell('n', '>CW', 'H', false, 'ipHCipHwWn.');
        Cell('n', '>CW', '', true, 'ipH-Cip-H-W-nip-.');
        Cell('n', '>CS', 'H', false, 'ipHCiprSn.');
        Cell('n', '>CS', '', true, 'ipH-Cip-rS-nip-.');
        Cell('n', '>Cs', 'H', false, 'ipHCipr+sn.');
        Cell('n', '>Cs', '', true, 'ipH-Cip-r+s-nip-.');
        Cell('n', '>Cq', 'H', false, 'ipHCipH!B');
        Cell('n', '>Cq', '', true, 'ipH-Cip-H+q+nip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_t_1()
    begin
        Cell('t', 'o', 'H', false, 'ipHH!B');
        Cell('t', 'o', '', true, 'ipH+H+oip-tip-.');
        Cell('t', 'U', 'H', false, 'ipHH!B');
        Cell('t', 'U', '', true, 'ipH+H+U+tip-.');
        Cell('t', 'X', 'H', false, 'ipHH!B');
        Cell('t', 'X', '', true, 'ipH+H-X-tip-.');
        Cell('t', 'W', 'H', false, 'ipHH!B');
        Cell('t', 'W', '', true, 'ipH+H-W-tip-.');
        Cell('t', 'S', 'H', false, 'ipHrSt.');
        Cell('t', 'S', '', true, 'ipH+rS+tip-.');
        Cell('t', 's', 'H', false, 'ipHr+st.');
        Cell('t', 's', '', true, 'ipH+r+s+tip-.');
        Cell('t', 'q', 'H', false, 'ipHH!B');
        Cell('t', 'q', '', true, 'ipH+H+q+tip-.');
        Cell('t', '1o', 'H', false, 'ipH1H!B');
        Cell('t', '1o', '', true, 'ipH+1+H+oip-tip-.');
        Cell('t', '1U', 'H', false, 'ipH1H!B');
        Cell('t', '1U', '', true, 'ipH+1+H+U+tip-.');
        Cell('t', '1X', 'H', false, 'ipH1H!B');
        Cell('t', '1X', '', true, 'ipH+1+H-X-tip-.');
        Cell('t', '1W', 'H', false, 'ipH1H!B');
        Cell('t', '1W', '', true, 'ipH+1+H-W-tip-.');
        Cell('t', '1S', 'H', false, 'ipH1rSt.');
        Cell('t', '1S', '', true, 'ipH+1+rS+tip-.');
        Cell('t', '1s', 'H', false, 'ipH1r+st.');
        Cell('t', '1s', '', true, 'ipH+1+r+s+tip-.');
        Cell('t', '1q', 'H', false, 'ipH1H!B');
        Cell('t', '1q', '', true, 'ipH+1+H+q+tip-.');
        Cell('t', '0o', 'H', false, 'ipH0H!B');
        Cell('t', '0o', '', true, 'ipH+0-H-oip-tip-.');
        Cell('t', '0U', 'H', false, 'ipH0H!B');
        Cell('t', '0U', '', true, 'ipH+0-H-U-tip-.');
        Cell('t', '0X', 'H', false, 'ipH0H!B');
        Cell('t', '0X', '', true, 'ipH+0-H-X-tip-.');
        Cell('t', '0W', 'H', false, 'ipH0H!B');
        Cell('t', '0W', '', true, 'ipH+0-H-W-tip-.');
        Cell('t', '0S', 'H', false, 'ipH0rSt.');
        Cell('t', '0S', '', true, 'ipH+0-rS-tip-.');
        Cell('t', '0s', 'H', false, 'ipH0r+st.');
        Cell('t', '0s', '', true, 'ipH+0-r+s-tip-.');
        Cell('t', '0q', 'H', false, 'ipH0H!B');
        Cell('t', '0q', '', true, 'ipH+0-H+q+tip-.');
        Cell('t', 'Xo', 'H', false, 'ipHHXH!B');
        Cell('t', 'Xo', '', true, 'ipH+H-X-H-oip-tip-.');
        Cell('t', 'XU', 'H', false, 'ipHHXH!B');
        Cell('t', 'XU', '', true, 'ipH+H-X-H-U-tip-.');
        Cell('t', 'XX', 'H', false, 'ipHHXH!B');
        Cell('t', 'XX', '', true, 'ipH+H-X-H-X-tip-.');
        Cell('t', 'XW', 'H', false, 'ipHHXH!B');
        Cell('t', 'XW', '', true, 'ipH+H-X-H-W-tip-.');
        Cell('t', 'XS', 'H', false, 'ipHHXrSt.');
        Cell('t', 'XS', '', true, 'ipH+H-X-rS-tip-.');
        Cell('t', 'Xs', 'H', false, 'ipHHXr+st.');
        Cell('t', 'Xs', '', true, 'ipH+H-X-r+s-tip-.');
        Cell('t', 'Xq', 'H', false, 'ipHHXH!B');
        Cell('t', 'Xq', '', true, 'ipH+H-X-H+q+tip-.');
        Cell('t', 'Wo', 'H', false, 'ipHHWH!B');
        Cell('t', 'Wo', '', true, 'ipH+H-W-H-oip-tip-.');
        Cell('t', 'WU', 'H', false, 'ipHHWH!B');
        Cell('t', 'WU', '', true, 'ipH+H-W-H-U-tip-.');
        Cell('t', 'WX', 'H', false, 'ipHHWH!B');
        Cell('t', 'WX', '', true, 'ipH+H-W-H-X-tip-.');
        Cell('t', 'WW', 'H', false, 'ipHHWH!B');
        Cell('t', 'WW', '', true, 'ipH+H-W-H-W-tip-.');
        Cell('t', 'WS', 'H', false, 'ipHHWrSt.');
        Cell('t', 'WS', '', true, 'ipH+H-W-rS-tip-.');
        Cell('t', 'Ws', 'H', false, 'ipHHWr+st.');
        Cell('t', 'Ws', '', true, 'ipH+H-W-r+s-tip-.');
        Cell('t', 'Wq', 'H', false, 'ipHHWH!B');
        Cell('t', 'Wq', '', true, 'ipH+H-W-H+q+tip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_t_2()
    begin
        Cell('t', 'So', 'H', false, 'ipHrSH!B');
        Cell('t', 'So', '', true, 'ipH+rS+H+oip-tip-.');
        Cell('t', 'SU', 'H', false, 'ipHrSH!B');
        Cell('t', 'SU', '', true, 'ipH+rS+H+U+tip-.');
        Cell('t', 'SX', 'H', false, 'ipHrSH!B');
        Cell('t', 'SX', '', true, 'ipH+rS+H-X-tip-.');
        Cell('t', 'SW', 'H', false, 'ipHrSH!B');
        Cell('t', 'SW', '', true, 'ipH+rS+H-W-tip-.');
        Cell('t', 'SS', 'H', false, 'ipHrS!R');
        Cell('t', 'SS', '', true, 'ipH+rS+!Rip-');
        Cell('t', 'Ss', 'H', false, 'ipHrS-st.');
        Cell('t', 'Ss', '', true, 'ipH+rS+-s+tip-.');
        Cell('t', 'Sq', 'H', false, 'ipHrSH!B');
        Cell('t', 'Sq', '', true, 'ipH+rS+H+q+tip-.');
        Cell('t', 'qo', 'H', false, 'ipHHqH!B');
        Cell('t', 'qo', '', true, 'ipH+H+q+H+oip-tip-.');
        Cell('t', 'qU', 'H', false, 'ipHHqH!B');
        Cell('t', 'qU', '', true, 'ipH+H+q+H+U+tip-.');
        Cell('t', 'qX', 'H', false, 'ipHHqH!B');
        Cell('t', 'qX', '', true, 'ipH+H+q+H-X-tip-.');
        Cell('t', 'qW', 'H', false, 'ipHHqH!B');
        Cell('t', 'qW', '', true, 'ipH+H+q+H-W-tip-.');
        Cell('t', 'qS', 'H', false, 'ipHHqrSt.');
        Cell('t', 'qS', '', true, 'ipH+H+q+rS+tip-.');
        Cell('t', 'qs', 'H', false, 'ipHHqr+st.');
        Cell('t', 'qs', '', true, 'ipH+H+q+r+s+tip-.');
        Cell('t', 'qq', 'H', false, 'ipHHqH!B');
        Cell('t', 'qq', '', true, 'ipH+H+q+H+q+tip-.');
        Cell('t', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('t', 'oo', '', true, 'ipH+H+oip-H-oip-tip-.');
        Cell('t', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('t', 'oU', '', true, 'ipH+H+oip-H-U-tip-.');
        Cell('t', 'oX', 'H', false, 'ipHHoipH!B');
        Cell('t', 'oX', '', true, 'ipH+H+oip-H-X-tip-.');
        Cell('t', 'oW', 'H', false, 'ipHHoipH!B');
        Cell('t', 'oW', '', true, 'ipH+H+oip-H-W-tip-.');
        Cell('t', 'oS', 'H', false, 'ipHHoiprSt.');
        Cell('t', 'oS', '', true, 'ipH+H+oip-rS-tip-.');
        Cell('t', 'os', 'H', false, 'ipHHoipr+st.');
        Cell('t', 'os', '', true, 'ipH+H+oip-r+s-tip-.');
        Cell('t', 'oq', 'H', false, 'ipHHoipH!B');
        Cell('t', 'oq', '', true, 'ipH+H+oip-H+q+tip-.');
        Cell('t', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('t', 'Uo', '', true, 'ipH+H+U+H+oip-tip-.');
        Cell('t', 'UU', 'H', false, 'ipHHUH!B');
        Cell('t', 'UU', '', true, 'ipH+H+U+H+U+tip-.');
        Cell('t', 'UX', 'H', false, 'ipHHUH!B');
        Cell('t', 'UX', '', true, 'ipH+H+U+H-X-tip-.');
        Cell('t', 'UW', 'H', false, 'ipHHUH!B');
        Cell('t', 'UW', '', true, 'ipH+H+U+H-W-tip-.');
        Cell('t', 'US', 'H', false, 'ipHHUrSt.');
        Cell('t', 'US', '', true, 'ipH+H+U+rS+tip-.');
        Cell('t', 'Us', 'H', false, 'ipHHUr+st.');
        Cell('t', 'Us', '', true, 'ipH+H+U+r+s+tip-.');
        Cell('t', 'Uq', 'H', false, 'ipHHUH!B');
        Cell('t', 'Uq', '', true, 'ipH+H+U+H+q+tip-.');
        Cell('t', 'Co', 'H', false, 'ipHCipH!B');
        Cell('t', 'Co', '', true, 'ipH+Cip-H-oip-tip-.');
        Cell('t', 'CU', 'H', false, 'ipHCipH!B');
        Cell('t', 'CU', '', true, 'ipH+Cip-H-U-tip-.');
        Cell('t', 'CX', 'H', false, 'ipHCipH!B');
        Cell('t', 'CX', '', true, 'ipH+Cip-H-X-tip-.');
        Cell('t', 'CW', 'H', false, 'ipHCipH!B');
        Cell('t', 'CW', '', true, 'ipH+Cip-H-W-tip-.');
        Cell('t', 'CS', 'H', false, 'ipHCiprSt.');
        Cell('t', 'CS', '', true, 'ipH+Cip-rS-tip-.');
        Cell('t', 'Cs', 'H', false, 'ipHCipr+st.');
        Cell('t', 'Cs', '', true, 'ipH+Cip-r+s-tip-.');
        Cell('t', 'Cq', 'H', false, 'ipHCipH!B');
        Cell('t', 'Cq', '', true, 'ipH+Cip-H+q+tip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_t_1()
    begin
        Cell('t', '>o', 'H', false, 'ipHipH!B');
        Cell('t', '>o', '', true, 'ipH+ipH-oip-tip-.');
        Cell('t', '>U', 'H', false, 'ipHipH!B');
        Cell('t', '>U', '', true, 'ipH+ipH-U-tip-.');
        Cell('t', '>X', 'H', false, 'ipHipH!B');
        Cell('t', '>X', '', true, 'ipH+ipH-X-tip-.');
        Cell('t', '>W', 'H', false, 'ipHipH!B');
        Cell('t', '>W', '', true, 'ipH+ipH-W-tip-.');
        Cell('t', '>S', 'H', false, 'ipHiprSt.');
        Cell('t', '>S', '', true, 'ipH+iprS-tip-.');
        Cell('t', '>s', 'H', false, 'ipHipr+st.');
        Cell('t', '>s', '', true, 'ipH+ipr+s-tip-.');
        Cell('t', '>q', 'H', false, 'ipHipH!B');
        Cell('t', '>q', '', true, 'ipH+ipH+q+tip-.');
        Cell('t', '>1o', 'H', false, 'ipHip1H!B');
        Cell('t', '>1o', '', true, 'ipH+ip1+H+oip-tip-.');
        Cell('t', '>1U', 'H', false, 'ipHip1H!B');
        Cell('t', '>1U', '', true, 'ipH+ip1+H+U+tip-.');
        Cell('t', '>1X', 'H', false, 'ipHip1H!B');
        Cell('t', '>1X', '', true, 'ipH+ip1+H-X-tip-.');
        Cell('t', '>1W', 'H', false, 'ipHip1H!B');
        Cell('t', '>1W', '', true, 'ipH+ip1+H-W-tip-.');
        Cell('t', '>1S', 'H', false, 'ipHip1rSt.');
        Cell('t', '>1S', '', true, 'ipH+ip1+rS+tip-.');
        Cell('t', '>1s', 'H', false, 'ipHip1r+st.');
        Cell('t', '>1s', '', true, 'ipH+ip1+r+s+tip-.');
        Cell('t', '>1q', 'H', false, 'ipHip1H!B');
        Cell('t', '>1q', '', true, 'ipH+ip1+H+q+tip-.');
        Cell('t', '>0o', 'H', false, 'ipHip0H!B');
        Cell('t', '>0o', '', true, 'ipH+ip0-H-oip-tip-.');
        Cell('t', '>0U', 'H', false, 'ipHip0H!B');
        Cell('t', '>0U', '', true, 'ipH+ip0-H-U-tip-.');
        Cell('t', '>0X', 'H', false, 'ipHip0H!B');
        Cell('t', '>0X', '', true, 'ipH+ip0-H-X-tip-.');
        Cell('t', '>0W', 'H', false, 'ipHip0H!B');
        Cell('t', '>0W', '', true, 'ipH+ip0-H-W-tip-.');
        Cell('t', '>0S', 'H', false, 'ipHip0rSt.');
        Cell('t', '>0S', '', true, 'ipH+ip0-rS-tip-.');
        Cell('t', '>0s', 'H', false, 'ipHip0r+st.');
        Cell('t', '>0s', '', true, 'ipH+ip0-r+s-tip-.');
        Cell('t', '>0q', 'H', false, 'ipHip0H!B');
        Cell('t', '>0q', '', true, 'ipH+ip0-H+q+tip-.');
        Cell('t', '>Xo', 'H', false, 'ipHipHXH!B');
        Cell('t', '>Xo', '', true, 'ipH+ipH-X-H-oip-tip-.');
        Cell('t', '>XU', 'H', false, 'ipHipHXH!B');
        Cell('t', '>XU', '', true, 'ipH+ipH-X-H-U-tip-.');
        Cell('t', '>XX', 'H', false, 'ipHipHXH!B');
        Cell('t', '>XX', '', true, 'ipH+ipH-X-H-X-tip-.');
        Cell('t', '>XW', 'H', false, 'ipHipHXH!B');
        Cell('t', '>XW', '', true, 'ipH+ipH-X-H-W-tip-.');
        Cell('t', '>XS', 'H', false, 'ipHipHXrSt.');
        Cell('t', '>XS', '', true, 'ipH+ipH-X-rS-tip-.');
        Cell('t', '>Xs', 'H', false, 'ipHipHXr+st.');
        Cell('t', '>Xs', '', true, 'ipH+ipH-X-r+s-tip-.');
        Cell('t', '>Xq', 'H', false, 'ipHipHXH!B');
        Cell('t', '>Xq', '', true, 'ipH+ipH-X-H+q+tip-.');
        Cell('t', '>Wo', 'H', false, 'ipHipHWH!B');
        Cell('t', '>Wo', '', true, 'ipH+ipH-W-H-oip-tip-.');
        Cell('t', '>WU', 'H', false, 'ipHipHWH!B');
        Cell('t', '>WU', '', true, 'ipH+ipH-W-H-U-tip-.');
        Cell('t', '>WX', 'H', false, 'ipHipHWH!B');
        Cell('t', '>WX', '', true, 'ipH+ipH-W-H-X-tip-.');
        Cell('t', '>WW', 'H', false, 'ipHipHWH!B');
        Cell('t', '>WW', '', true, 'ipH+ipH-W-H-W-tip-.');
        Cell('t', '>WS', 'H', false, 'ipHipHWrSt.');
        Cell('t', '>WS', '', true, 'ipH+ipH-W-rS-tip-.');
        Cell('t', '>Ws', 'H', false, 'ipHipHWr+st.');
        Cell('t', '>Ws', '', true, 'ipH+ipH-W-r+s-tip-.');
        Cell('t', '>Wq', 'H', false, 'ipHipHWH!B');
        Cell('t', '>Wq', '', true, 'ipH+ipH-W-H+q+tip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_t_2()
    begin
        Cell('t', '>So', 'H', false, 'ipHiprSH!B');
        Cell('t', '>So', '', true, 'ipH+iprS-H-oip-tip-.');
        Cell('t', '>SU', 'H', false, 'ipHiprSH!B');
        Cell('t', '>SU', '', true, 'ipH+iprS-H-U-tip-.');
        Cell('t', '>SX', 'H', false, 'ipHiprSH!B');
        Cell('t', '>SX', '', true, 'ipH+iprS-H-X-tip-.');
        Cell('t', '>SW', 'H', false, 'ipHiprSH!B');
        Cell('t', '>SW', '', true, 'ipH+iprS-H-W-tip-.');
        Cell('t', '>SS', 'H', false, 'ipHiprS!R');
        Cell('t', '>SS', '', true, 'ipH+iprS-!Rip-');
        Cell('t', '>Ss', 'H', false, 'ipHiprS-st.');
        Cell('t', '>Ss', '', true, 'ipH+iprS--s-tip-.');
        Cell('t', '>Sq', 'H', false, 'ipHiprSH!B');
        Cell('t', '>Sq', '', true, 'ipH+iprS-H+q+tip-.');
        Cell('t', '>qo', 'H', false, 'ipHipHqH!B');
        Cell('t', '>qo', '', true, 'ipH+ipH+q+H+oip-tip-.');
        Cell('t', '>qU', 'H', false, 'ipHipHqH!B');
        Cell('t', '>qU', '', true, 'ipH+ipH+q+H+U+tip-.');
        Cell('t', '>qX', 'H', false, 'ipHipHqH!B');
        Cell('t', '>qX', '', true, 'ipH+ipH+q+H-X-tip-.');
        Cell('t', '>qW', 'H', false, 'ipHipHqH!B');
        Cell('t', '>qW', '', true, 'ipH+ipH+q+H-W-tip-.');
        Cell('t', '>qS', 'H', false, 'ipHipHqrSt.');
        Cell('t', '>qS', '', true, 'ipH+ipH+q+rS+tip-.');
        Cell('t', '>qs', 'H', false, 'ipHipHqr+st.');
        Cell('t', '>qs', '', true, 'ipH+ipH+q+r+s+tip-.');
        Cell('t', '>qq', 'H', false, 'ipHipHqH!B');
        Cell('t', '>qq', '', true, 'ipH+ipH+q+H+q+tip-.');
        Cell('t', '>oo', 'H', false, 'ipHipHoipH!B');
        Cell('t', '>oo', '', true, 'ipH+ipH-oip-H-oip-tip-.');
        Cell('t', '>oU', 'H', false, 'ipHipHoipH!B');
        Cell('t', '>oU', '', true, 'ipH+ipH-oip-H-U-tip-.');
        Cell('t', '>oX', 'H', false, 'ipHipHoipH!B');
        Cell('t', '>oX', '', true, 'ipH+ipH-oip-H-X-tip-.');
        Cell('t', '>oW', 'H', false, 'ipHipHoipH!B');
        Cell('t', '>oW', '', true, 'ipH+ipH-oip-H-W-tip-.');
        Cell('t', '>oS', 'H', false, 'ipHipHoiprSt.');
        Cell('t', '>oS', '', true, 'ipH+ipH-oip-rS-tip-.');
        Cell('t', '>os', 'H', false, 'ipHipHoipr+st.');
        Cell('t', '>os', '', true, 'ipH+ipH-oip-r+s-tip-.');
        Cell('t', '>oq', 'H', false, 'ipHipHoipH!B');
        Cell('t', '>oq', '', true, 'ipH+ipH-oip-H+q+tip-.');
        Cell('t', '>Uo', 'H', false, 'ipHipHUH!B');
        Cell('t', '>Uo', '', true, 'ipH+ipH-U-H-oip-tip-.');
        Cell('t', '>UU', 'H', false, 'ipHipHUH!B');
        Cell('t', '>UU', '', true, 'ipH+ipH-U-H-U-tip-.');
        Cell('t', '>UX', 'H', false, 'ipHipHUH!B');
        Cell('t', '>UX', '', true, 'ipH+ipH-U-H-X-tip-.');
        Cell('t', '>UW', 'H', false, 'ipHipHUH!B');
        Cell('t', '>UW', '', true, 'ipH+ipH-U-H-W-tip-.');
        Cell('t', '>US', 'H', false, 'ipHipHUrSt.');
        Cell('t', '>US', '', true, 'ipH+ipH-U-rS-tip-.');
        Cell('t', '>Us', 'H', false, 'ipHipHUr+st.');
        Cell('t', '>Us', '', true, 'ipH+ipH-U-r+s-tip-.');
        Cell('t', '>Uq', 'H', false, 'ipHipHUH!B');
        Cell('t', '>Uq', '', true, 'ipH+ipH-U-H+q+tip-.');
        Cell('t', '>Co', 'H', false, 'ipHCipH!B');
        Cell('t', '>Co', '', true, 'ipH+Cip-H-oip-tip-.');
        Cell('t', '>CU', 'H', false, 'ipHCipH!B');
        Cell('t', '>CU', '', true, 'ipH+Cip-H-U-tip-.');
        Cell('t', '>CX', 'H', false, 'ipHCipH!B');
        Cell('t', '>CX', '', true, 'ipH+Cip-H-X-tip-.');
        Cell('t', '>CW', 'H', false, 'ipHCipH!B');
        Cell('t', '>CW', '', true, 'ipH+Cip-H-W-tip-.');
        Cell('t', '>CS', 'H', false, 'ipHCiprSt.');
        Cell('t', '>CS', '', true, 'ipH+Cip-rS-tip-.');
        Cell('t', '>Cs', 'H', false, 'ipHCipr+st.');
        Cell('t', '>Cs', '', true, 'ipH+Cip-r+s-tip-.');
        Cell('t', '>Cq', 'H', false, 'ipHCipH!B');
        Cell('t', '>Cq', '', true, 'ipH+Cip-H+q+tip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Entry_1()
    begin
        Cell('1U', 'o', 'H', false, 'ip1HH!B');
        Cell('1U', 'o', '', true, 'ip1+H+H+oip-U+.');
        Cell('1U', 'U', 'H', false, 'ip1HH!B');
        Cell('1U', 'U', '', true, 'ip1+H+H+U+U+.');
        Cell('1U', 'Xo', 'H', false, 'ip1HHXH!B');
        Cell('1U', 'Xo', '', true, 'ip1+H+H-X-H-oip-U-.');
        Cell('1U', 'XU', 'H', false, 'ip1HHXH!B');
        Cell('1U', 'XU', '', true, 'ip1+H+H-X-H-U-U-.');
        Cell('1U', 'Wo', 'H', false, 'ip1HHWH!B');
        Cell('1U', 'Wo', '', true, 'ip1+H+H-W-H-oip-U-.');
        Cell('1U', 'WU', 'H', false, 'ip1HHWH!B');
        Cell('1U', 'WU', '', true, 'ip1+H+H-W-H-U-U-.');
        Cell('1U', 'So', 'H', false, 'ip1HrSH!B');
        Cell('1U', 'So', '', true, 'ip1+H+rS+H+oip-U+.');
        Cell('1U', 'SU', 'H', false, 'ip1HrSH!B');
        Cell('1U', 'SU', '', true, 'ip1+H+rS+H+U+U+.');
        Cell('1U', 'qo', 'H', false, 'ip1HHqH!B');
        Cell('1U', 'qo', '', true, 'ip1+H+H+q+H+oip-U+.');
        Cell('1U', 'qU', 'H', false, 'ip1HHqH!B');
        Cell('1U', 'qU', '', true, 'ip1+H+H+q+H+U+U+.');
        Cell('1U', 'oo', 'H', false, 'ip1HHoipH!B');
        Cell('1U', 'oo', '', true, 'ip1+H+H+oip-H-oip-U+.');
        Cell('1U', 'oU', 'H', false, 'ip1HHoipH!B');
        Cell('1U', 'oU', '', true, 'ip1+H+H+oip-H-U-U+.');
        Cell('1U', 'Uo', 'H', false, 'ip1HHUH!B');
        Cell('1U', 'Uo', '', true, 'ip1+H+H+U+H+oip-U+.');
        Cell('1U', 'UU', 'H', false, 'ip1HHUH!B');
        Cell('1U', 'UU', '', true, 'ip1+H+H+U+H+U+U+.');
        Cell('U', 'o', 'H', false, 'ipHHwoU.');
        Cell('U', 'o', '', true, 'ipH-H-oip-U-.');
        Cell('U', 'U', 'H', false, 'ipHHwUU.');
        Cell('U', 'U', '', true, 'ipH-H-U-U-.');
        Cell('U', 'Xo', 'H', false, 'ipHHXHwoU.');
        Cell('U', 'Xo', '', true, 'ipH-H-X-H-oip-U-.');
        Cell('U', 'XU', 'H', false, 'ipHHXHwUU.');
        Cell('U', 'XU', '', true, 'ipH-H-X-H-U-U-.');
        Cell('U', 'Wo', 'H', false, 'ipHHWHwoU.');
        Cell('U', 'Wo', '', true, 'ipH-H-W-H-oip-U-.');
        Cell('U', 'WU', 'H', false, 'ipHHWHwUU.');
        Cell('U', 'WU', '', true, 'ipH-H-W-H-U-U-.');
        Cell('U', 'So', 'H', false, 'ipHrSHwoU.');
        Cell('U', 'So', '', true, 'ipH-rS-H-oip-U-.');
        Cell('U', 'SU', 'H', false, 'ipHrSHwUU.');
        Cell('U', 'SU', '', true, 'ipH-rS-H-U-U-.');
        Cell('U', 'qo', 'H', false, 'ipHHqH!B');
        Cell('U', 'qo', '', true, 'ipH-H+q+H+oip-U+.');
        Cell('U', 'qU', 'H', false, 'ipHHqH!B');
        Cell('U', 'qU', '', true, 'ipH-H+q+H+U+U+.');
        Cell('U', 'oo', 'H', false, 'ipHHoipHwoU.');
        Cell('U', 'oo', '', true, 'ipH-H-oip-H-oip-U-.');
        Cell('U', 'oU', 'H', false, 'ipHHoipHwUU.');
        Cell('U', 'oU', '', true, 'ipH-H-oip-H-U-U-.');
        Cell('U', 'Uo', 'H', false, 'ipHHUHwoU.');
        Cell('U', 'Uo', '', true, 'ipH-H-U-H-oip-U-.');
        Cell('U', 'UU', 'H', false, 'ipHHUHwUU.');
        Cell('U', 'UU', '', true, 'ipH-H-U-H-U-U-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Entry_2()
    begin
        Cell('1o', 'o', 'H', false, 'ip1HH!B');
        Cell('1o', 'o', '', true, 'ip1+H+H+oip-oip-.');
        Cell('1o', 'U', 'H', false, 'ip1HH!B');
        Cell('1o', 'U', '', true, 'ip1+H+H+U+oip-.');
        Cell('1o', 'Xo', 'H', false, 'ip1HHXH!B');
        Cell('1o', 'Xo', '', true, 'ip1+H+H-X-H-oip-oip-.');
        Cell('1o', 'XU', 'H', false, 'ip1HHXH!B');
        Cell('1o', 'XU', '', true, 'ip1+H+H-X-H-U-oip-.');
        Cell('1o', 'Wo', 'H', false, 'ip1HHWH!B');
        Cell('1o', 'Wo', '', true, 'ip1+H+H-W-H-oip-oip-.');
        Cell('1o', 'WU', 'H', false, 'ip1HHWH!B');
        Cell('1o', 'WU', '', true, 'ip1+H+H-W-H-U-oip-.');
        Cell('1o', 'So', 'H', false, 'ip1HrSH!B');
        Cell('1o', 'So', '', true, 'ip1+H+rS+H+oip-oip-.');
        Cell('1o', 'SU', 'H', false, 'ip1HrSH!B');
        Cell('1o', 'SU', '', true, 'ip1+H+rS+H+U+oip-.');
        Cell('1o', 'qo', 'H', false, 'ip1HHqH!B');
        Cell('1o', 'qo', '', true, 'ip1+H+H+q+H+oip-oip-.');
        Cell('1o', 'qU', 'H', false, 'ip1HHqH!B');
        Cell('1o', 'qU', '', true, 'ip1+H+H+q+H+U+oip-.');
        Cell('1o', 'oo', 'H', false, 'ip1HHoipH!B');
        Cell('1o', 'oo', '', true, 'ip1+H+H+oip-H-oip-oip-.');
        Cell('1o', 'oU', 'H', false, 'ip1HHoipH!B');
        Cell('1o', 'oU', '', true, 'ip1+H+H+oip-H-U-oip-.');
        Cell('1o', 'Uo', 'H', false, 'ip1HHUH!B');
        Cell('1o', 'Uo', '', true, 'ip1+H+H+U+H+oip-oip-.');
        Cell('1o', 'UU', 'H', false, 'ip1HHUH!B');
        Cell('1o', 'UU', '', true, 'ip1+H+H+U+H+U+oip-.');
        Cell('Q', 'o', 'H', false, 'ipHH!B');
        Cell('Q', 'o', '', true, 'ipH+H+oip-Qip-.');
        Cell('Q', 'U', 'H', false, 'ipHH!B');
        Cell('Q', 'U', '', true, 'ipH+H+U+Qip-.');
        Cell('Q', 'Xo', 'H', false, 'ipHHXH!B');
        Cell('Q', 'Xo', '', true, 'ipH+H-X-H-oip-Qip-.');
        Cell('Q', 'XU', 'H', false, 'ipHHXH!B');
        Cell('Q', 'XU', '', true, 'ipH+H-X-H-U-Qip-.');
        Cell('Q', 'Wo', 'H', false, 'ipHHWH!B');
        Cell('Q', 'Wo', '', true, 'ipH+H-W-H-oip-Qip-.');
        Cell('Q', 'WU', 'H', false, 'ipHHWH!B');
        Cell('Q', 'WU', '', true, 'ipH+H-W-H-U-Qip-.');
        Cell('Q', 'So', 'H', false, 'ipHrSH!B');
        Cell('Q', 'So', '', true, 'ipH+rS+H+oip-Qip-.');
        Cell('Q', 'SU', 'H', false, 'ipHrSH!B');
        Cell('Q', 'SU', '', true, 'ipH+rS+H+U+Qip-.');
        Cell('Q', 'qo', 'H', false, 'ipHHqH!B');
        Cell('Q', 'qo', '', true, 'ipH+H+q+H+oip-Qip-.');
        Cell('Q', 'qU', 'H', false, 'ipHHqH!B');
        Cell('Q', 'qU', '', true, 'ipH+H+q+H+U+Qip-.');
        Cell('Q', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('Q', 'oo', '', true, 'ipH+H+oip-H-oip-Qip-.');
        Cell('Q', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('Q', 'oU', '', true, 'ipH+H+oip-H-U-Qip-.');
        Cell('Q', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('Q', 'Uo', '', true, 'ipH+H+U+H+oip-Qip-.');
        Cell('Q', 'UU', 'H', false, 'ipHHUH!B');
        Cell('Q', 'UU', '', true, 'ipH+H+U+H+U+Qip-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Entry_3()
    begin
        Cell('q', 'o', 'H', false, 'ipHH!B');
        Cell('q', 'o', '', true, 'ipH+H+oip-q+.');
        Cell('q', 'U', 'H', false, 'ipHH!B');
        Cell('q', 'U', '', true, 'ipH+H+U+q+.');
        Cell('q', 'Xo', 'H', false, 'ipHHXH!B');
        Cell('q', 'Xo', '', true, 'ipH+H-X-H-oip-q-.');
        Cell('q', 'XU', 'H', false, 'ipHHXH!B');
        Cell('q', 'XU', '', true, 'ipH+H-X-H-U-q-.');
        Cell('q', 'Wo', 'H', false, 'ipHHWH!B');
        Cell('q', 'Wo', '', true, 'ipH+H-W-H-oip-q-.');
        Cell('q', 'WU', 'H', false, 'ipHHWH!B');
        Cell('q', 'WU', '', true, 'ipH+H-W-H-U-q-.');
        Cell('q', 'So', 'H', false, 'ipHrSH!B');
        Cell('q', 'So', '', true, 'ipH+rS+H+oip-q+.');
        Cell('q', 'SU', 'H', false, 'ipHrSH!B');
        Cell('q', 'SU', '', true, 'ipH+rS+H+U+q+.');
        Cell('q', 'qo', 'H', false, 'ipHHqH!B');
        Cell('q', 'qo', '', true, 'ipH+H+q+H+oip-q+.');
        Cell('q', 'qU', 'H', false, 'ipHHqH!B');
        Cell('q', 'qU', '', true, 'ipH+H+q+H+U+q+.');
        Cell('q', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('q', 'oo', '', true, 'ipH+H+oip-H-oip-q+.');
        Cell('q', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('q', 'oU', '', true, 'ipH+H+oip-H-U-q+.');
        Cell('q', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('q', 'Uo', '', true, 'ipH+H+U+H+oip-q+.');
        Cell('q', 'UU', 'H', false, 'ipHHUH!B');
        Cell('q', 'UU', '', true, 'ipH+H+U+H+U+q+.');
        Check();
    end;

    local procedure Cell(TestPlan: Text; HandlerPlan: Text; Arm: Text; Getter: Boolean; Expected: Text)
    var
        V: Report "RHS Off";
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
                        'n': Report.RunModal(Report::"RHS Off");
                        'f': Report.RunModal(Report::"RHS Off", false, false);
                        't': Report.RunModal(Report::"RHS Off", true, false);
                        'r': Report.Run(Report::"RHS Off");
                        'g': Report.Run(Report::"RHS Off", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Off"));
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
        Report.RunModal(Report::"RHS Off");
        Cells := Every.ToText();
        Failed := Bad;
        Every.Clear();
        Bad := false;
        if Failed then
            Error('%1', 'cells ' + Cells);
    end;

    [ReportHandler]
    procedure Handler(var Rep: Report "RHS Off")
    var
        Mine: Report "RHS Off";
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
                        'n': Report.RunModal(Report::"RHS Off");
                        'f': Report.RunModal(Report::"RHS Off", false, false);
                        't': Report.RunModal(Report::"RHS Off", true, false);
                        'r': Report.Run(Report::"RHS Off");
                        'g': Report.Run(Report::"RHS Off", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Off"));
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
                        'n': Report.RunModal(Report::"RHS Off");
                        'f': Report.RunModal(Report::"RHS Off", false, false);
                        't': Report.RunModal(Report::"RHS Off", true, false);
                        'r': Report.Run(Report::"RHS Off");
                        'g': Report.Run(Report::"RHS Off", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Off"));
                    end;
                    Log.Add(Step);
                    if Log.Getter() then
                        Log.Flag(Rep.UseRequestPage());
                end;
        end;
    end;

    var
        Log: Codeunit "RHS Log Off";
        Every: TextBuilder;
        Bad: Boolean;
}
