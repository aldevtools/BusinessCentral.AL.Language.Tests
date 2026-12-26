// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: what calls on one report variable do with a [ReportHandler] bound is what is under test
// Fixtures used: tables 95292 and 95293 of ReportHandlerStatePage.al; own report 95023 and codeunit 95292
// State table of one report variable, a processing-only report with a request page. A test holds many cells. A cell is a plan of steps of the
// test, a plan of steps of the handler, and whether the handler or the test inserts a row afterwards.
// Steps: 1 0 UseRequestPage(true/false), X Execute, W Print, S SaveAs (answer not used), s SaveAs (answer used),
// q RunRequestPage, o Run, U RunModal, C Clear, each on the variable; static: n RunModal(id), f RunModal(id,false,false),
// t RunModal(id,true,false), r Run(id), g Run(id,false,false), Q RunRequestPage(id). In a handler plan > switches from
// the handed variable to a second variable of the handler.
// Log tokens: i OnInitReport, p request page OnInit, O OnOpenPage, r OnPreReport, H handler call, w the handler
// inserted, + and - the UseRequestPage() getter, !B "a transaction must be started", !R "has been run", . end.
// Every log is what BC 28.5 wrote.
// BC versions: 27, 28, 29

codeunit 95292 "RHS Log Proc"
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

report 95023 "RHS Proc"
{
    UsageCategory = None;
    ProcessingOnly = true;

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
        Log: Codeunit "RHS Log Proc";
}

codeunit 95296 "RHS Proc State Tests"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test_1()
    begin
        Cell('o', '', 'T', false, 'ipH!B');
        Cell('o', '', '', true, 'ipH+oip+.');
        Cell('U', '', 'T', false, 'ipH!B');
        Cell('U', '', '', true, 'ipH+U+.');
        Cell('X', '', 'T', false, 'iprX.');
        Cell('X', '', '', true, 'iprX-.');
        Cell('W', '', 'T', false, 'iprW.');
        Cell('W', '', '', true, 'iprW-.');
        Cell('S', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('S', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('s', '', 'T', false, 'ip-s.');
        Cell('s', '', '', true, 'ip-s+.');
        Cell('q', '', 'T', false, 'ipH!B');
        Cell('q', '', '', true, 'ipH+q+.');
        Cell('1o', '', 'T', false, 'ip1H!B');
        Cell('1o', '', '', true, 'ip1+H+oip+.');
        Cell('1U', '', 'T', false, 'ip1H!B');
        Cell('1U', '', '', true, 'ip1+H+U+.');
        Cell('1X', '', 'T', false, 'ip1rX.');
        Cell('1X', '', '', true, 'ip1+rX-.');
        Cell('1W', '', 'T', false, 'ip1rW.');
        Cell('1W', '', '', true, 'ip1+rW-.');
        Cell('1S', '', 'T', false, 'ip1!Report 95011 is a processing-only report. Output cannot be r');
        Cell('1S', '', '', true, 'ip1+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('1s', '', 'T', false, 'ip1-s.');
        Cell('1s', '', '', true, 'ip1+-s+.');
        Cell('1q', '', 'T', false, 'ip1H!B');
        Cell('1q', '', '', true, 'ip1+H+q+.');
        Cell('0o', '', 'T', false, 'ip0ro.');
        Cell('0o', '', '', true, 'ip0-roip+.');
        Cell('0U', '', 'T', false, 'ip0rU.');
        Cell('0U', '', '', true, 'ip0-rU-.');
        Cell('0X', '', 'T', false, 'ip0rX.');
        Cell('0X', '', '', true, 'ip0-rX-.');
        Cell('0W', '', 'T', false, 'ip0rW.');
        Cell('0W', '', '', true, 'ip0-rW-.');
        Cell('0S', '', 'T', false, 'ip0!Report 95011 is a processing-only report. Output cannot be r');
        Cell('0S', '', '', true, 'ip0-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('0s', '', 'T', false, 'ip0-s.');
        Cell('0s', '', '', true, 'ip0--s-.');
        Cell('0q', '', 'T', false, 'ip0H!B');
        Cell('0q', '', '', true, 'ip0-H+q+.');
        Cell('Xo', '', 'T', false, 'iprX!R');
        Cell('Xo', '', '', true, 'iprX-!Rip+');
        Cell('XU', '', 'T', false, 'iprX!R');
        Cell('XU', '', '', true, 'iprX-!Rip+');
        Cell('XX', '', 'T', false, 'iprX!R');
        Cell('XX', '', '', true, 'iprX-!R-');
        Cell('XW', '', 'T', false, 'iprX!R');
        Cell('XW', '', '', true, 'iprX-!R-');
        Cell('XS', '', 'T', false, 'iprX!Report 95011 is a processing-only report. Output cannot be r');
        Cell('XS', '', '', true, 'iprX-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('Xs', '', 'T', false, 'iprX-s.');
        Cell('Xs', '', '', true, 'iprX--s-.');
        Cell('Xq', '', 'T', false, 'iprXH!B');
        Cell('Xq', '', '', true, 'iprX-H+q+.');
        Cell('Wo', '', 'T', false, 'iprW!R');
        Cell('Wo', '', '', true, 'iprW-!Rip+');
        Cell('WU', '', 'T', false, 'iprW!R');
        Cell('WU', '', '', true, 'iprW-!Rip+');
        Cell('WX', '', 'T', false, 'iprW!R');
        Cell('WX', '', '', true, 'iprW-!R-');
        Cell('WW', '', 'T', false, 'iprW!R');
        Cell('WW', '', '', true, 'iprW-!R-');
        Cell('WS', '', 'T', false, 'iprW!Report 95011 is a processing-only report. Output cannot be r');
        Cell('WS', '', '', true, 'iprW-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('Ws', '', 'T', false, 'iprW-s.');
        Cell('Ws', '', '', true, 'iprW--s-.');
        Cell('Wq', '', 'T', false, 'iprWH!B');
        Cell('Wq', '', '', true, 'iprW-H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test_2()
    begin
        Cell('So', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('So', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+H+oip+.');
        Cell('SU', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('SU', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+H+U+.');
        Cell('SX', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rrX.');
        Cell('SX', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rX-.');
        Cell('SW', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rrW.');
        Cell('SW', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rW-.');
        Cell('SS', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r!Report 95011 is a processing-only report. Output cannot be r');
        Cell('SS', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Ss', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r-s.');
        Cell('Ss', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+-s+.');
        Cell('Sq', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('Sq', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+H+q+.');
        Cell('qo', '', 'T', false, 'ipHqH!B');
        Cell('qo', '', '', true, 'ipH+q+H+oip+.');
        Cell('qU', '', 'T', false, 'ipHqH!B');
        Cell('qU', '', '', true, 'ipH+q+H+U+.');
        Cell('qX', '', 'T', false, 'ipHqrX.');
        Cell('qX', '', '', true, 'ipH+q+rX-.');
        Cell('qW', '', 'T', false, 'ipHqrW.');
        Cell('qW', '', '', true, 'ipH+q+rW-.');
        Cell('qS', '', 'T', false, 'ipHq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', '', '', true, 'ipH+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qs', '', 'T', false, 'ipHq-s.');
        Cell('qs', '', '', true, 'ipH+q+-s+.');
        Cell('qq', '', 'T', false, 'ipHqH!B');
        Cell('qq', '', '', true, 'ipH+q+H+q+.');
        Cell('oo', '', 'T', false, 'ipHoipH!B');
        Cell('oo', '', '', true, 'ipH+oip+H+oip+.');
        Cell('oU', '', 'T', false, 'ipHoipH!B');
        Cell('oU', '', '', true, 'ipH+oip+H+U+.');
        Cell('oX', '', 'T', false, 'ipHoiprX.');
        Cell('oX', '', '', true, 'ipH+oip+rX-.');
        Cell('oW', '', 'T', false, 'ipHoiprW.');
        Cell('oW', '', '', true, 'ipH+oip+rW-.');
        Cell('oS', '', 'T', false, 'ipHoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', '', '', true, 'ipH+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('os', '', 'T', false, 'ipHoip-s.');
        Cell('os', '', '', true, 'ipH+oip+-s+.');
        Cell('oq', '', 'T', false, 'ipHoipH!B');
        Cell('oq', '', '', true, 'ipH+oip+H+q+.');
        Cell('Uo', '', 'T', false, 'ipHUH!B');
        Cell('Uo', '', '', true, 'ipH+U+H+oip+.');
        Cell('UU', '', 'T', false, 'ipHUH!B');
        Cell('UU', '', '', true, 'ipH+U+H+U+.');
        Cell('UX', '', 'T', false, 'ipHUrX.');
        Cell('UX', '', '', true, 'ipH+U+rX-.');
        Cell('UW', '', 'T', false, 'ipHUrW.');
        Cell('UW', '', '', true, 'ipH+U+rW-.');
        Cell('US', '', 'T', false, 'ipHU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', '', '', true, 'ipH+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Us', '', 'T', false, 'ipHU-s.');
        Cell('Us', '', '', true, 'ipH+U+-s+.');
        Cell('Uq', '', 'T', false, 'ipHUH!B');
        Cell('Uq', '', '', true, 'ipH+U+H+q+.');
        Cell('Co', '', 'T', false, 'CipH!B');
        Cell('Co', '', '', true, 'Cip+H+oip+.');
        Cell('CU', '', 'T', false, 'CipH!B');
        Cell('CU', '', '', true, 'Cip+H+U+.');
        Cell('CX', '', 'T', false, 'CiprX.');
        Cell('CX', '', '', true, 'Cip+rX-.');
        Cell('CW', '', 'T', false, 'CiprW.');
        Cell('CW', '', '', true, 'Cip+rW-.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_n_1()
    begin
        Cell('n', 'o', 'H', false, 'ipHH!B');
        Cell('n', 'o', '', true, 'ipH+H+oip+nip+.');
        Cell('n', 'U', 'H', false, 'ipHH!B');
        Cell('n', 'U', '', true, 'ipH+H+U+nip+.');
        Cell('n', 'X', 'H', false, 'ipHrXn.');
        Cell('n', 'X', '', true, 'ipH+rX-nip+.');
        Cell('n', 'W', 'H', false, 'ipHrWn.');
        Cell('n', 'W', '', true, 'ipH+rW-nip+.');
        Cell('n', 'S', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 's', 'H', false, 'ipH-sn.');
        Cell('n', 's', '', true, 'ipH+-s+nip+.');
        Cell('n', 'q', 'H', false, 'ipHH!B');
        Cell('n', 'q', '', true, 'ipH+H+q+nip+.');
        Cell('n', '1o', 'H', false, 'ipH1H!B');
        Cell('n', '1o', '', true, 'ipH+1+H+oip+nip+.');
        Cell('n', '1U', 'H', false, 'ipH1H!B');
        Cell('n', '1U', '', true, 'ipH+1+H+U+nip+.');
        Cell('n', '1X', 'H', false, 'ipH1rXn.');
        Cell('n', '1X', '', true, 'ipH+1+rX-nip+.');
        Cell('n', '1W', 'H', false, 'ipH1rWn.');
        Cell('n', '1W', '', true, 'ipH+1+rW-nip+.');
        Cell('n', '1S', 'H', false, 'ipH1!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '1S', '', true, 'ipH+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1s', 'H', false, 'ipH1-sn.');
        Cell('n', '1s', '', true, 'ipH+1+-s+nip+.');
        Cell('n', '1q', 'H', false, 'ipH1H!B');
        Cell('n', '1q', '', true, 'ipH+1+H+q+nip+.');
        Cell('n', '0o', 'H', false, 'ipH0ron.');
        Cell('n', '0o', '', true, 'ipH+0-roip+nip+.');
        Cell('n', '0U', 'H', false, 'ipH0rUn.');
        Cell('n', '0U', '', true, 'ipH+0-rU-nip+.');
        Cell('n', '0X', 'H', false, 'ipH0rXn.');
        Cell('n', '0X', '', true, 'ipH+0-rX-nip+.');
        Cell('n', '0W', 'H', false, 'ipH0rWn.');
        Cell('n', '0W', '', true, 'ipH+0-rW-nip+.');
        Cell('n', '0S', 'H', false, 'ipH0!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '0S', '', true, 'ipH+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0s', 'H', false, 'ipH0-sn.');
        Cell('n', '0s', '', true, 'ipH+0--s-nip+.');
        Cell('n', '0q', 'H', false, 'ipH0H!B');
        Cell('n', '0q', '', true, 'ipH+0-H+q+nip+.');
        Cell('n', 'Xo', 'H', false, 'ipHrX!R');
        Cell('n', 'Xo', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XU', 'H', false, 'ipHrX!R');
        Cell('n', 'XU', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XX', 'H', false, 'ipHrX!R');
        Cell('n', 'XX', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XW', 'H', false, 'ipHrX!R');
        Cell('n', 'XW', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XS', 'H', false, 'ipHrX!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'XS', '', true, 'ipH+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Xs', 'H', false, 'ipHrX-sn.');
        Cell('n', 'Xs', '', true, 'ipH+rX--s-nip+.');
        Cell('n', 'Xq', 'H', false, 'ipHrXH!B');
        Cell('n', 'Xq', '', true, 'ipH+rX-H+q+nip+.');
        Cell('n', 'Wo', 'H', false, 'ipHrW!R');
        Cell('n', 'Wo', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WU', 'H', false, 'ipHrW!R');
        Cell('n', 'WU', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WX', 'H', false, 'ipHrW!R');
        Cell('n', 'WX', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WW', 'H', false, 'ipHrW!R');
        Cell('n', 'WW', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WS', 'H', false, 'ipHrW!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'WS', '', true, 'ipH+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Ws', 'H', false, 'ipHrW-sn.');
        Cell('n', 'Ws', '', true, 'ipH+rW--s-nip+.');
        Cell('n', 'Wq', 'H', false, 'ipHrWH!B');
        Cell('n', 'Wq', '', true, 'ipH+rW-H+q+nip+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed_n_2()
    begin
        Cell('n', 'So', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'So', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SX', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SX', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SW', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SW', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SS', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SS', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Ss', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'Ss', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Sq', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'Sq', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qo', 'H', false, 'ipHHqH!B');
        Cell('n', 'qo', '', true, 'ipH+H+q+H+oip+nip+.');
        Cell('n', 'qU', 'H', false, 'ipHHqH!B');
        Cell('n', 'qU', '', true, 'ipH+H+q+H+U+nip+.');
        Cell('n', 'qX', 'H', false, 'ipHHqrXn.');
        Cell('n', 'qX', '', true, 'ipH+H+q+rX-nip+.');
        Cell('n', 'qW', 'H', false, 'ipHHqrWn.');
        Cell('n', 'qW', '', true, 'ipH+H+q+rW-nip+.');
        Cell('n', 'qS', 'H', false, 'ipHHq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'qS', '', true, 'ipH+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qs', 'H', false, 'ipHHq-sn.');
        Cell('n', 'qs', '', true, 'ipH+H+q+-s+nip+.');
        Cell('n', 'qq', 'H', false, 'ipHHqH!B');
        Cell('n', 'qq', '', true, 'ipH+H+q+H+q+nip+.');
        Cell('n', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('n', 'oo', '', true, 'ipH+H+oip+H+oip+nip+.');
        Cell('n', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('n', 'oU', '', true, 'ipH+H+oip+H+U+nip+.');
        Cell('n', 'oX', 'H', false, 'ipHHoiprXn.');
        Cell('n', 'oX', '', true, 'ipH+H+oip+rX-nip+.');
        Cell('n', 'oW', 'H', false, 'ipHHoiprWn.');
        Cell('n', 'oW', '', true, 'ipH+H+oip+rW-nip+.');
        Cell('n', 'oS', 'H', false, 'ipHHoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'oS', '', true, 'ipH+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'os', 'H', false, 'ipHHoip-sn.');
        Cell('n', 'os', '', true, 'ipH+H+oip+-s+nip+.');
        Cell('n', 'oq', 'H', false, 'ipHHoipH!B');
        Cell('n', 'oq', '', true, 'ipH+H+oip+H+q+nip+.');
        Cell('n', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('n', 'Uo', '', true, 'ipH+H+U+H+oip+nip+.');
        Cell('n', 'UU', 'H', false, 'ipHHUH!B');
        Cell('n', 'UU', '', true, 'ipH+H+U+H+U+nip+.');
        Cell('n', 'UX', 'H', false, 'ipHHUrXn.');
        Cell('n', 'UX', '', true, 'ipH+H+U+rX-nip+.');
        Cell('n', 'UW', 'H', false, 'ipHHUrWn.');
        Cell('n', 'UW', '', true, 'ipH+H+U+rW-nip+.');
        Cell('n', 'US', 'H', false, 'ipHHU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'US', '', true, 'ipH+H+U+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Us', 'H', false, 'ipHHU-sn.');
        Cell('n', 'Us', '', true, 'ipH+H+U+-s+nip+.');
        Cell('n', 'Uq', 'H', false, 'ipHHUH!B');
        Cell('n', 'Uq', '', true, 'ipH+H+U+H+q+nip+.');
        Cell('n', 'Co', 'H', false, 'ipHCipH!B');
        Cell('n', 'Co', '', true, 'ipH+Cip+H+oip+nip+.');
        Cell('n', 'CU', 'H', false, 'ipHCipH!B');
        Cell('n', 'CU', '', true, 'ipH+Cip+H+U+nip+.');
        Cell('n', 'CX', 'H', false, 'ipHCiprXn.');
        Cell('n', 'CX', '', true, 'ipH+Cip+rX-nip+.');
        Cell('n', 'CW', 'H', false, 'ipHCiprWn.');
        Cell('n', 'CW', '', true, 'ipH+Cip+rW-nip+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_n_1()
    begin
        Cell('n', '>o', 'H', false, 'ipHipH!B');
        Cell('n', '>o', '', true, 'ipH+ipH+oip+nip+.');
        Cell('n', '>U', 'H', false, 'ipHipH!B');
        Cell('n', '>U', '', true, 'ipH+ipH+U+nip+.');
        Cell('n', '>X', 'H', false, 'ipHiprXn.');
        Cell('n', '>X', '', true, 'ipH+iprX-nip+.');
        Cell('n', '>W', 'H', false, 'ipHiprWn.');
        Cell('n', '>W', '', true, 'ipH+iprW-nip+.');
        Cell('n', '>S', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>S', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>s', 'H', false, 'ipHip-sn.');
        Cell('n', '>s', '', true, 'ipH+ip-s+nip+.');
        Cell('n', '>q', 'H', false, 'ipHipH!B');
        Cell('n', '>q', '', true, 'ipH+ipH+q+nip+.');
        Cell('n', '>1o', 'H', false, 'ipHip1H!B');
        Cell('n', '>1o', '', true, 'ipH+ip1+H+oip+nip+.');
        Cell('n', '>1U', 'H', false, 'ipHip1H!B');
        Cell('n', '>1U', '', true, 'ipH+ip1+H+U+nip+.');
        Cell('n', '>1X', 'H', false, 'ipHip1rXn.');
        Cell('n', '>1X', '', true, 'ipH+ip1+rX-nip+.');
        Cell('n', '>1W', 'H', false, 'ipHip1rWn.');
        Cell('n', '>1W', '', true, 'ipH+ip1+rW-nip+.');
        Cell('n', '>1S', 'H', false, 'ipHip1!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>1S', '', true, 'ipH+ip1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>1s', 'H', false, 'ipHip1-sn.');
        Cell('n', '>1s', '', true, 'ipH+ip1+-s+nip+.');
        Cell('n', '>1q', 'H', false, 'ipHip1H!B');
        Cell('n', '>1q', '', true, 'ipH+ip1+H+q+nip+.');
        Cell('n', '>0o', 'H', false, 'ipHip0ron.');
        Cell('n', '>0o', '', true, 'ipH+ip0-roip+nip+.');
        Cell('n', '>0U', 'H', false, 'ipHip0rUn.');
        Cell('n', '>0U', '', true, 'ipH+ip0-rU-nip+.');
        Cell('n', '>0X', 'H', false, 'ipHip0rXn.');
        Cell('n', '>0X', '', true, 'ipH+ip0-rX-nip+.');
        Cell('n', '>0W', 'H', false, 'ipHip0rWn.');
        Cell('n', '>0W', '', true, 'ipH+ip0-rW-nip+.');
        Cell('n', '>0S', 'H', false, 'ipHip0!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>0S', '', true, 'ipH+ip0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>0s', 'H', false, 'ipHip0-sn.');
        Cell('n', '>0s', '', true, 'ipH+ip0--s-nip+.');
        Cell('n', '>0q', 'H', false, 'ipHip0H!B');
        Cell('n', '>0q', '', true, 'ipH+ip0-H+q+nip+.');
        Cell('n', '>Xo', 'H', false, 'ipHiprX!R');
        Cell('n', '>Xo', '', true, 'ipH+iprX-!Rip+');
        Cell('n', '>XU', 'H', false, 'ipHiprX!R');
        Cell('n', '>XU', '', true, 'ipH+iprX-!Rip+');
        Cell('n', '>XX', 'H', false, 'ipHiprX!R');
        Cell('n', '>XX', '', true, 'ipH+iprX-!Rip+');
        Cell('n', '>XW', 'H', false, 'ipHiprX!R');
        Cell('n', '>XW', '', true, 'ipH+iprX-!Rip+');
        Cell('n', '>XS', 'H', false, 'ipHiprX!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>XS', '', true, 'ipH+iprX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>Xs', 'H', false, 'ipHiprX-sn.');
        Cell('n', '>Xs', '', true, 'ipH+iprX--s-nip+.');
        Cell('n', '>Xq', 'H', false, 'ipHiprXH!B');
        Cell('n', '>Xq', '', true, 'ipH+iprX-H+q+nip+.');
        Cell('n', '>Wo', 'H', false, 'ipHiprW!R');
        Cell('n', '>Wo', '', true, 'ipH+iprW-!Rip+');
        Cell('n', '>WU', 'H', false, 'ipHiprW!R');
        Cell('n', '>WU', '', true, 'ipH+iprW-!Rip+');
        Cell('n', '>WX', 'H', false, 'ipHiprW!R');
        Cell('n', '>WX', '', true, 'ipH+iprW-!Rip+');
        Cell('n', '>WW', 'H', false, 'ipHiprW!R');
        Cell('n', '>WW', '', true, 'ipH+iprW-!Rip+');
        Cell('n', '>WS', 'H', false, 'ipHiprW!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>WS', '', true, 'ipH+iprW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>Ws', 'H', false, 'ipHiprW-sn.');
        Cell('n', '>Ws', '', true, 'ipH+iprW--s-nip+.');
        Cell('n', '>Wq', 'H', false, 'ipHiprWH!B');
        Cell('n', '>Wq', '', true, 'ipH+iprW-H+q+nip+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Second_n_2()
    begin
        Cell('n', '>So', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>So', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>SU', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>SU', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>SX', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>SX', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>SW', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>SW', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>SS', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>SS', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>Ss', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>Ss', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>Sq', 'H', false, 'ipHip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>Sq', '', true, 'ipH+ip!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>qo', 'H', false, 'ipHipHqH!B');
        Cell('n', '>qo', '', true, 'ipH+ipH+q+H+oip+nip+.');
        Cell('n', '>qU', 'H', false, 'ipHipHqH!B');
        Cell('n', '>qU', '', true, 'ipH+ipH+q+H+U+nip+.');
        Cell('n', '>qX', 'H', false, 'ipHipHqrXn.');
        Cell('n', '>qX', '', true, 'ipH+ipH+q+rX-nip+.');
        Cell('n', '>qW', 'H', false, 'ipHipHqrWn.');
        Cell('n', '>qW', '', true, 'ipH+ipH+q+rW-nip+.');
        Cell('n', '>qS', 'H', false, 'ipHipHq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>qS', '', true, 'ipH+ipH+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>qs', 'H', false, 'ipHipHq-sn.');
        Cell('n', '>qs', '', true, 'ipH+ipH+q+-s+nip+.');
        Cell('n', '>qq', 'H', false, 'ipHipHqH!B');
        Cell('n', '>qq', '', true, 'ipH+ipH+q+H+q+nip+.');
        Cell('n', '>oo', 'H', false, 'ipHipHoipH!B');
        Cell('n', '>oo', '', true, 'ipH+ipH+oip+H+oip+nip+.');
        Cell('n', '>oU', 'H', false, 'ipHipHoipH!B');
        Cell('n', '>oU', '', true, 'ipH+ipH+oip+H+U+nip+.');
        Cell('n', '>oX', 'H', false, 'ipHipHoiprXn.');
        Cell('n', '>oX', '', true, 'ipH+ipH+oip+rX-nip+.');
        Cell('n', '>oW', 'H', false, 'ipHipHoiprWn.');
        Cell('n', '>oW', '', true, 'ipH+ipH+oip+rW-nip+.');
        Cell('n', '>oS', 'H', false, 'ipHipHoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>oS', '', true, 'ipH+ipH+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>os', 'H', false, 'ipHipHoip-sn.');
        Cell('n', '>os', '', true, 'ipH+ipH+oip+-s+nip+.');
        Cell('n', '>oq', 'H', false, 'ipHipHoipH!B');
        Cell('n', '>oq', '', true, 'ipH+ipH+oip+H+q+nip+.');
        Cell('n', '>Uo', 'H', false, 'ipHipHUH!B');
        Cell('n', '>Uo', '', true, 'ipH+ipH+U+H+oip+nip+.');
        Cell('n', '>UU', 'H', false, 'ipHipHUH!B');
        Cell('n', '>UU', '', true, 'ipH+ipH+U+H+U+nip+.');
        Cell('n', '>UX', 'H', false, 'ipHipHUrXn.');
        Cell('n', '>UX', '', true, 'ipH+ipH+U+rX-nip+.');
        Cell('n', '>UW', 'H', false, 'ipHipHUrWn.');
        Cell('n', '>UW', '', true, 'ipH+ipH+U+rW-nip+.');
        Cell('n', '>US', 'H', false, 'ipHipHU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '>US', '', true, 'ipH+ipH+U+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '>Us', 'H', false, 'ipHipHU-sn.');
        Cell('n', '>Us', '', true, 'ipH+ipH+U+-s+nip+.');
        Cell('n', '>Uq', 'H', false, 'ipHipHUH!B');
        Cell('n', '>Uq', '', true, 'ipH+ipH+U+H+q+nip+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Entry_1()
    begin
        Cell('t', 'o', 'H', false, 'ipHH!B');
        Cell('t', 'o', '', true, 'ipH+H+oip+tip+.');
        Cell('t', 'U', 'H', false, 'ipHH!B');
        Cell('t', 'U', '', true, 'ipH+H+U+tip+.');
        Cell('t', 'Xo', 'H', false, 'ipHrX!R');
        Cell('t', 'Xo', '', true, 'ipH+rX-!Rip+');
        Cell('t', 'XU', 'H', false, 'ipHrX!R');
        Cell('t', 'XU', '', true, 'ipH+rX-!Rip+');
        Cell('t', 'Wo', 'H', false, 'ipHrW!R');
        Cell('t', 'Wo', '', true, 'ipH+rW-!Rip+');
        Cell('t', 'WU', 'H', false, 'ipHrW!R');
        Cell('t', 'WU', '', true, 'ipH+rW-!Rip+');
        Cell('t', 'So', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('t', 'So', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('t', 'SU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('t', 'SU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('t', 'qo', 'H', false, 'ipHHqH!B');
        Cell('t', 'qo', '', true, 'ipH+H+q+H+oip+tip+.');
        Cell('t', 'qU', 'H', false, 'ipHHqH!B');
        Cell('t', 'qU', '', true, 'ipH+H+q+H+U+tip+.');
        Cell('t', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('t', 'oo', '', true, 'ipH+H+oip+H+oip+tip+.');
        Cell('t', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('t', 'oU', '', true, 'ipH+H+oip+H+U+tip+.');
        Cell('t', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('t', 'Uo', '', true, 'ipH+H+U+H+oip+tip+.');
        Cell('t', 'UU', 'H', false, 'ipHHUH!B');
        Cell('t', 'UU', '', true, 'ipH+H+U+H+U+tip+.');
        Cell('U', 'o', 'H', false, 'ipHH!B');
        Cell('U', 'o', '', true, 'ipH+H+oip+U+.');
        Cell('U', 'U', 'H', false, 'ipHH!B');
        Cell('U', 'U', '', true, 'ipH+H+U+U+.');
        Cell('U', 'Xo', 'H', false, 'ipHrX!R');
        Cell('U', 'Xo', '', true, 'ipH+rX-!Rip+');
        Cell('U', 'XU', 'H', false, 'ipHrX!R');
        Cell('U', 'XU', '', true, 'ipH+rX-!Rip+');
        Cell('U', 'Wo', 'H', false, 'ipHrW!R');
        Cell('U', 'Wo', '', true, 'ipH+rW-!Rip+');
        Cell('U', 'WU', 'H', false, 'ipHrW!R');
        Cell('U', 'WU', '', true, 'ipH+rW-!Rip+');
        Cell('U', 'So', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('U', 'So', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('U', 'SU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('U', 'SU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('U', 'qo', 'H', false, 'ipHHqH!B');
        Cell('U', 'qo', '', true, 'ipH+H+q+H+oip+U+.');
        Cell('U', 'qU', 'H', false, 'ipHHqH!B');
        Cell('U', 'qU', '', true, 'ipH+H+q+H+U+U+.');
        Cell('U', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('U', 'oo', '', true, 'ipH+H+oip+H+oip+U+.');
        Cell('U', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('U', 'oU', '', true, 'ipH+H+oip+H+U+U+.');
        Cell('U', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('U', 'Uo', '', true, 'ipH+H+U+H+oip+U+.');
        Cell('U', 'UU', 'H', false, 'ipHHUH!B');
        Cell('U', 'UU', '', true, 'ipH+H+U+H+U+U+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Entry_2()
    begin
        Cell('1U', 'o', 'H', false, 'ip1HH!B');
        Cell('1U', 'o', '', true, 'ip1+H+H+oip+U+.');
        Cell('1U', 'U', 'H', false, 'ip1HH!B');
        Cell('1U', 'U', '', true, 'ip1+H+H+U+U+.');
        Cell('1U', 'Xo', 'H', false, 'ip1HrX!R');
        Cell('1U', 'Xo', '', true, 'ip1+H+rX-!Rip+');
        Cell('1U', 'XU', 'H', false, 'ip1HrX!R');
        Cell('1U', 'XU', '', true, 'ip1+H+rX-!Rip+');
        Cell('1U', 'Wo', 'H', false, 'ip1HrW!R');
        Cell('1U', 'Wo', '', true, 'ip1+H+rW-!Rip+');
        Cell('1U', 'WU', 'H', false, 'ip1HrW!R');
        Cell('1U', 'WU', '', true, 'ip1+H+rW-!Rip+');
        Cell('1U', 'So', 'H', false, 'ip1H!Report 95011 is a processing-only report. Output cannot be r');
        Cell('1U', 'So', '', true, 'ip1+H+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('1U', 'SU', 'H', false, 'ip1H!Report 95011 is a processing-only report. Output cannot be r');
        Cell('1U', 'SU', '', true, 'ip1+H+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('1U', 'qo', 'H', false, 'ip1HHqH!B');
        Cell('1U', 'qo', '', true, 'ip1+H+H+q+H+oip+U+.');
        Cell('1U', 'qU', 'H', false, 'ip1HHqH!B');
        Cell('1U', 'qU', '', true, 'ip1+H+H+q+H+U+U+.');
        Cell('1U', 'oo', 'H', false, 'ip1HHoipH!B');
        Cell('1U', 'oo', '', true, 'ip1+H+H+oip+H+oip+U+.');
        Cell('1U', 'oU', 'H', false, 'ip1HHoipH!B');
        Cell('1U', 'oU', '', true, 'ip1+H+H+oip+H+U+U+.');
        Cell('1U', 'Uo', 'H', false, 'ip1HHUH!B');
        Cell('1U', 'Uo', '', true, 'ip1+H+H+U+H+oip+U+.');
        Cell('1U', 'UU', 'H', false, 'ip1HHUH!B');
        Cell('1U', 'UU', '', true, 'ip1+H+H+U+H+U+U+.');
        Cell('r', 'o', 'H', false, 'ipHH!B');
        Cell('r', 'o', '', true, 'ipH+H+oip+rip+.');
        Cell('r', 'U', 'H', false, 'ipHH!B');
        Cell('r', 'U', '', true, 'ipH+H+U+rip+.');
        Cell('r', 'Xo', 'H', false, 'ipHrX!R');
        Cell('r', 'Xo', '', true, 'ipH+rX-!Rip+');
        Cell('r', 'XU', 'H', false, 'ipHrX!R');
        Cell('r', 'XU', '', true, 'ipH+rX-!Rip+');
        Cell('r', 'Wo', 'H', false, 'ipHrW!R');
        Cell('r', 'Wo', '', true, 'ipH+rW-!Rip+');
        Cell('r', 'WU', 'H', false, 'ipHrW!R');
        Cell('r', 'WU', '', true, 'ipH+rW-!Rip+');
        Cell('r', 'So', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('r', 'So', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('r', 'SU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('r', 'SU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('r', 'qo', 'H', false, 'ipHHqH!B');
        Cell('r', 'qo', '', true, 'ipH+H+q+H+oip+rip+.');
        Cell('r', 'qU', 'H', false, 'ipHHqH!B');
        Cell('r', 'qU', '', true, 'ipH+H+q+H+U+rip+.');
        Cell('r', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('r', 'oo', '', true, 'ipH+H+oip+H+oip+rip+.');
        Cell('r', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('r', 'oU', '', true, 'ipH+H+oip+H+U+rip+.');
        Cell('r', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('r', 'Uo', '', true, 'ipH+H+U+H+oip+rip+.');
        Cell('r', 'UU', 'H', false, 'ipHHUH!B');
        Cell('r', 'UU', '', true, 'ipH+H+U+H+U+rip+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Entry_3()
    begin
        Cell('o', 'o', 'H', false, 'ipHH!B');
        Cell('o', 'o', '', true, 'ipH+H+oip+oip+.');
        Cell('o', 'U', 'H', false, 'ipHH!B');
        Cell('o', 'U', '', true, 'ipH+H+U+oip+.');
        Cell('o', 'Xo', 'H', false, 'ipHrX!R');
        Cell('o', 'Xo', '', true, 'ipH+rX-!Rip+');
        Cell('o', 'XU', 'H', false, 'ipHrX!R');
        Cell('o', 'XU', '', true, 'ipH+rX-!Rip+');
        Cell('o', 'Wo', 'H', false, 'ipHrW!R');
        Cell('o', 'Wo', '', true, 'ipH+rW-!Rip+');
        Cell('o', 'WU', 'H', false, 'ipHrW!R');
        Cell('o', 'WU', '', true, 'ipH+rW-!Rip+');
        Cell('o', 'So', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('o', 'So', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('o', 'SU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('o', 'SU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('o', 'qo', 'H', false, 'ipHHqH!B');
        Cell('o', 'qo', '', true, 'ipH+H+q+H+oip+oip+.');
        Cell('o', 'qU', 'H', false, 'ipHHqH!B');
        Cell('o', 'qU', '', true, 'ipH+H+q+H+U+oip+.');
        Cell('o', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('o', 'oo', '', true, 'ipH+H+oip+H+oip+oip+.');
        Cell('o', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('o', 'oU', '', true, 'ipH+H+oip+H+U+oip+.');
        Cell('o', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('o', 'Uo', '', true, 'ipH+H+U+H+oip+oip+.');
        Cell('o', 'UU', 'H', false, 'ipHHUH!B');
        Cell('o', 'UU', '', true, 'ipH+H+U+H+U+oip+.');
        Cell('1o', 'o', 'H', false, 'ip1HH!B');
        Cell('1o', 'o', '', true, 'ip1+H+H+oip+oip+.');
        Cell('1o', 'U', 'H', false, 'ip1HH!B');
        Cell('1o', 'U', '', true, 'ip1+H+H+U+oip+.');
        Cell('1o', 'Xo', 'H', false, 'ip1HrX!R');
        Cell('1o', 'Xo', '', true, 'ip1+H+rX-!Rip+');
        Cell('1o', 'XU', 'H', false, 'ip1HrX!R');
        Cell('1o', 'XU', '', true, 'ip1+H+rX-!Rip+');
        Cell('1o', 'Wo', 'H', false, 'ip1HrW!R');
        Cell('1o', 'Wo', '', true, 'ip1+H+rW-!Rip+');
        Cell('1o', 'WU', 'H', false, 'ip1HrW!R');
        Cell('1o', 'WU', '', true, 'ip1+H+rW-!Rip+');
        Cell('1o', 'So', 'H', false, 'ip1H!Report 95011 is a processing-only report. Output cannot be r');
        Cell('1o', 'So', '', true, 'ip1+H+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('1o', 'SU', 'H', false, 'ip1H!Report 95011 is a processing-only report. Output cannot be r');
        Cell('1o', 'SU', '', true, 'ip1+H+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('1o', 'qo', 'H', false, 'ip1HHqH!B');
        Cell('1o', 'qo', '', true, 'ip1+H+H+q+H+oip+oip+.');
        Cell('1o', 'qU', 'H', false, 'ip1HHqH!B');
        Cell('1o', 'qU', '', true, 'ip1+H+H+q+H+U+oip+.');
        Cell('1o', 'oo', 'H', false, 'ip1HHoipH!B');
        Cell('1o', 'oo', '', true, 'ip1+H+H+oip+H+oip+oip+.');
        Cell('1o', 'oU', 'H', false, 'ip1HHoipH!B');
        Cell('1o', 'oU', '', true, 'ip1+H+H+oip+H+U+oip+.');
        Cell('1o', 'Uo', 'H', false, 'ip1HHUH!B');
        Cell('1o', 'Uo', '', true, 'ip1+H+H+U+H+oip+oip+.');
        Cell('1o', 'UU', 'H', false, 'ip1HHUH!B');
        Cell('1o', 'UU', '', true, 'ip1+H+H+U+H+U+oip+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Entry_4()
    begin
        Cell('Q', 'o', 'H', false, 'ipHH!B');
        Cell('Q', 'o', '', true, 'ipH+H+oip+Qip+.');
        Cell('Q', 'U', 'H', false, 'ipHH!B');
        Cell('Q', 'U', '', true, 'ipH+H+U+Qip+.');
        Cell('Q', 'Xo', 'H', false, 'ipHrX!R');
        Cell('Q', 'Xo', '', true, 'ipH+rX-!Rip+');
        Cell('Q', 'XU', 'H', false, 'ipHrX!R');
        Cell('Q', 'XU', '', true, 'ipH+rX-!Rip+');
        Cell('Q', 'Wo', 'H', false, 'ipHrW!R');
        Cell('Q', 'Wo', '', true, 'ipH+rW-!Rip+');
        Cell('Q', 'WU', 'H', false, 'ipHrW!R');
        Cell('Q', 'WU', '', true, 'ipH+rW-!Rip+');
        Cell('Q', 'So', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('Q', 'So', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('Q', 'SU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('Q', 'SU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('Q', 'qo', 'H', false, 'ipHHqH!B');
        Cell('Q', 'qo', '', true, 'ipH+H+q+H+oip+Qip+.');
        Cell('Q', 'qU', 'H', false, 'ipHHqH!B');
        Cell('Q', 'qU', '', true, 'ipH+H+q+H+U+Qip+.');
        Cell('Q', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('Q', 'oo', '', true, 'ipH+H+oip+H+oip+Qip+.');
        Cell('Q', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('Q', 'oU', '', true, 'ipH+H+oip+H+U+Qip+.');
        Cell('Q', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('Q', 'Uo', '', true, 'ipH+H+U+H+oip+Qip+.');
        Cell('Q', 'UU', 'H', false, 'ipHHUH!B');
        Cell('Q', 'UU', '', true, 'ipH+H+U+H+U+Qip+.');
        Cell('q', 'o', 'H', false, 'ipHH!B');
        Cell('q', 'o', '', true, 'ipH+H+oip+q+.');
        Cell('q', 'U', 'H', false, 'ipHH!B');
        Cell('q', 'U', '', true, 'ipH+H+U+q+.');
        Cell('q', 'Xo', 'H', false, 'ipHrX!R');
        Cell('q', 'Xo', '', true, 'ipH+rX-!R-');
        Cell('q', 'XU', 'H', false, 'ipHrX!R');
        Cell('q', 'XU', '', true, 'ipH+rX-!R-');
        Cell('q', 'Wo', 'H', false, 'ipHrW!R');
        Cell('q', 'Wo', '', true, 'ipH+rW-!R-');
        Cell('q', 'WU', 'H', false, 'ipHrW!R');
        Cell('q', 'WU', '', true, 'ipH+rW-!R-');
        Cell('q', 'So', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('q', 'So', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('q', 'SU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('q', 'SU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('q', 'qo', 'H', false, 'ipHHqH!B');
        Cell('q', 'qo', '', true, 'ipH+H+q+H+oip+q+.');
        Cell('q', 'qU', 'H', false, 'ipHHqH!B');
        Cell('q', 'qU', '', true, 'ipH+H+q+H+U+q+.');
        Cell('q', 'oo', 'H', false, 'ipHHoipH!B');
        Cell('q', 'oo', '', true, 'ipH+H+oip+H+oip+q+.');
        Cell('q', 'oU', 'H', false, 'ipHHoipH!B');
        Cell('q', 'oU', '', true, 'ipH+H+oip+H+U+q+.');
        Cell('q', 'Uo', 'H', false, 'ipHHUH!B');
        Cell('q', 'Uo', '', true, 'ipH+H+U+H+oip+q+.');
        Cell('q', 'UU', 'H', false, 'ipHHUH!B');
        Cell('q', 'UU', '', true, 'ipH+H+U+H+U+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Back_1()
    begin
        Cell('Uo', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be ripH!B');
        Cell('Uo', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+H+oip+.');
        Cell('UU', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be ripH!B');
        Cell('UU', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+H+U+.');
        Cell('UX', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be riprX.');
        Cell('UX', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+rX-.');
        Cell('US', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be rip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Uq', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be ripH!B');
        Cell('Uq', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+H+q+.');
        Cell('Uo', 'X', 'T', false, 'ipHrXU!R');
        Cell('Uo', 'X', '', true, 'ipH+rX-U-!Rip+');
        Cell('UU', 'X', 'T', false, 'ipHrXU!R');
        Cell('UU', 'X', '', true, 'ipH+rX-U-!Rip+');
        Cell('UX', 'X', 'T', false, 'ipHrXU!R');
        Cell('UX', 'X', '', true, 'ipH+rX-U-!R-');
        Cell('US', 'X', 'T', false, 'ipHrXU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', 'X', '', true, 'ipH+rX-U-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('Uq', 'X', 'T', false, 'ipHrXUH!B');
        Cell('Uq', 'X', '', true, 'ipH+rX-U-H+q+.');
        Cell('Uo', 'W', 'T', false, 'ipHrWU!R');
        Cell('Uo', 'W', '', true, 'ipH+rW-U-!Rip+');
        Cell('UU', 'W', 'T', false, 'ipHrWU!R');
        Cell('UU', 'W', '', true, 'ipH+rW-U-!Rip+');
        Cell('UX', 'W', 'T', false, 'ipHrWU!R');
        Cell('UX', 'W', '', true, 'ipH+rW-U-!R-');
        Cell('US', 'W', 'T', false, 'ipHrWU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', 'W', '', true, 'ipH+rW-U-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('Uq', 'W', 'T', false, 'ipHrWUH!B');
        Cell('Uq', 'W', '', true, 'ipH+rW-U-H+q+.');
        Cell('Uo', 'U', 'T', false, 'ipHHUUH!B');
        Cell('Uo', 'U', '', true, 'ipH+H+U+U+H+oip+.');
        Cell('UU', 'U', 'T', false, 'ipHHUUH!B');
        Cell('UU', 'U', '', true, 'ipH+H+U+U+H+U+.');
        Cell('UX', 'U', 'T', false, 'ipHHUUrX.');
        Cell('UX', 'U', '', true, 'ipH+H+U+U+rX-.');
        Cell('US', 'U', 'T', false, 'ipHHUU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', 'U', '', true, 'ipH+H+U+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Uq', 'U', 'T', false, 'ipHHUUH!B');
        Cell('Uq', 'U', '', true, 'ipH+H+U+U+H+q+.');
        Cell('Uo', 'o', 'T', false, 'ipHHoUH!B');
        Cell('Uo', 'o', '', true, 'ipH+H+oip+U+H+oip+.');
        Cell('UU', 'o', 'T', false, 'ipHHoUH!B');
        Cell('UU', 'o', '', true, 'ipH+H+oip+U+H+U+.');
        Cell('UX', 'o', 'T', false, 'ipHHoUrX.');
        Cell('UX', 'o', '', true, 'ipH+H+oip+U+rX-.');
        Cell('US', 'o', 'T', false, 'ipHHoU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', 'o', '', true, 'ipH+H+oip+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Uq', 'o', 'T', false, 'ipHHoUH!B');
        Cell('Uq', 'o', '', true, 'ipH+H+oip+U+H+q+.');
        Cell('Uo', 'q', 'T', false, 'ipHHqUH!B');
        Cell('Uo', 'q', '', true, 'ipH+H+q+U+H+oip+.');
        Cell('UU', 'q', 'T', false, 'ipHHqUH!B');
        Cell('UU', 'q', '', true, 'ipH+H+q+U+H+U+.');
        Cell('UX', 'q', 'T', false, 'ipHHqUrX.');
        Cell('UX', 'q', '', true, 'ipH+H+q+U+rX-.');
        Cell('US', 'q', 'T', false, 'ipHHqU!Report 95011 is a processing-only report. Output cannot be r');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Back_2()
    begin
        Cell('Uo', 'C', 'T', false, 'ipHCUH!B');
        Cell('Uo', 'C', '', true, 'ipH+Cip+U+H+oip+.');
        Cell('UU', 'C', 'T', false, 'ipHCUH!B');
        Cell('UU', 'C', '', true, 'ipH+Cip+U+H+U+.');
        Cell('UX', 'C', 'T', false, 'ipHCUrX.');
        Cell('UX', 'C', '', true, 'ipH+Cip+U+rX-.');
        Cell('US', 'C', 'T', false, 'ipHCU!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', 'C', '', true, 'ipH+Cip+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Uq', 'C', 'T', false, 'ipHCUH!B');
        Cell('Uq', 'C', '', true, 'ipH+Cip+U+H+q+.');
        Cell('Uo', '1', 'T', false, 'ipH1UH!B');
        Cell('Uo', '1', '', true, 'ipH+1+U+H+oip+.');
        Cell('UU', '1', 'T', false, 'ipH1UH!B');
        Cell('UU', '1', '', true, 'ipH+1+U+H+U+.');
        Cell('UX', '1', 'T', false, 'ipH1UrX.');
        Cell('UX', '1', '', true, 'ipH+1+U+rX-.');
        Cell('US', '1', 'T', false, 'ipH1U!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', '1', '', true, 'ipH+1+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Uq', '1', 'T', false, 'ipH1UH!B');
        Cell('Uq', '1', '', true, 'ipH+1+U+H+q+.');
        Cell('Uo', '0', 'T', false, 'ipH0Uro.');
        Cell('Uo', '0', '', true, 'ipH+0-U-roip+.');
        Cell('UU', '0', 'T', false, 'ipH0UrU.');
        Cell('UU', '0', '', true, 'ipH+0-U-rU-.');
        Cell('UX', '0', 'T', false, 'ipH0UrX.');
        Cell('UX', '0', '', true, 'ipH+0-U-rX-.');
        Cell('US', '0', 'T', false, 'ipH0U!Report 95011 is a processing-only report. Output cannot be r');
        Cell('US', '0', '', true, 'ipH+0-U-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('Uq', '0', 'T', false, 'ipH0UH!B');
        Cell('Uq', '0', '', true, 'ipH+0-U-H+q+.');
        Cell('oo', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be ripH!B');
        Cell('oo', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+H+oip+.');
        Cell('oU', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be ripH!B');
        Cell('oU', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+H+U+.');
        Cell('oX', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be riprX.');
        Cell('oX', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+rX-.');
        Cell('oS', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be rip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be ripH!B');
        Cell('oq', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+H+q+.');
        Cell('oo', 'X', 'T', false, 'ipHrXoipH!B');
        Cell('oo', 'X', '', true, 'ipH+rX-oip+H+oip+.');
        Cell('oU', 'X', 'T', false, 'ipHrXoipH!B');
        Cell('oU', 'X', '', true, 'ipH+rX-oip+H+U+.');
        Cell('oX', 'X', 'T', false, 'ipHrXoiprX.');
        Cell('oX', 'X', '', true, 'ipH+rX-oip+rX-.');
        Cell('oS', 'X', 'T', false, 'ipHrXoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', 'X', '', true, 'ipH+rX-oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', 'X', 'T', false, 'ipHrXoipH!B');
        Cell('oq', 'X', '', true, 'ipH+rX-oip+H+q+.');
        Cell('oo', 'W', 'T', false, 'ipHrWoipH!B');
        Cell('oo', 'W', '', true, 'ipH+rW-oip+H+oip+.');
        Cell('oU', 'W', 'T', false, 'ipHrWoipH!B');
        Cell('oU', 'W', '', true, 'ipH+rW-oip+H+U+.');
        Cell('oX', 'W', 'T', false, 'ipHrWoiprX.');
        Cell('oX', 'W', '', true, 'ipH+rW-oip+rX-.');
        Cell('oS', 'W', 'T', false, 'ipHrWoip!Report 95011 is a processing-only report. Output cannot be r');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Back_3()
    begin
        Cell('oo', 'U', 'T', false, 'ipHHUoipH!B');
        Cell('oo', 'U', '', true, 'ipH+H+U+oip+H+oip+.');
        Cell('oU', 'U', 'T', false, 'ipHHUoipH!B');
        Cell('oU', 'U', '', true, 'ipH+H+U+oip+H+U+.');
        Cell('oX', 'U', 'T', false, 'ipHHUoiprX.');
        Cell('oX', 'U', '', true, 'ipH+H+U+oip+rX-.');
        Cell('oS', 'U', 'T', false, 'ipHHUoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', 'U', '', true, 'ipH+H+U+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', 'U', 'T', false, 'ipHHUoipH!B');
        Cell('oq', 'U', '', true, 'ipH+H+U+oip+H+q+.');
        Cell('oo', 'o', 'T', false, 'ipHHooipH!B');
        Cell('oo', 'o', '', true, 'ipH+H+oip+oip+H+oip+.');
        Cell('oU', 'o', 'T', false, 'ipHHooipH!B');
        Cell('oU', 'o', '', true, 'ipH+H+oip+oip+H+U+.');
        Cell('oX', 'o', 'T', false, 'ipHHooiprX.');
        Cell('oX', 'o', '', true, 'ipH+H+oip+oip+rX-.');
        Cell('oS', 'o', 'T', false, 'ipHHooip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', 'o', '', true, 'ipH+H+oip+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', 'o', 'T', false, 'ipHHooipH!B');
        Cell('oq', 'o', '', true, 'ipH+H+oip+oip+H+q+.');
        Cell('oo', 'q', 'T', false, 'ipHHqoipH!B');
        Cell('oo', 'q', '', true, 'ipH+H+q+oip+H+oip+.');
        Cell('oU', 'q', 'T', false, 'ipHHqoipH!B');
        Cell('oU', 'q', '', true, 'ipH+H+q+oip+H+U+.');
        Cell('oX', 'q', 'T', false, 'ipHHqoiprX.');
        Cell('oX', 'q', '', true, 'ipH+H+q+oip+rX-.');
        Cell('oS', 'q', 'T', false, 'ipHHqoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', 'q', '', true, 'ipH+H+q+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', 'q', 'T', false, 'ipHHqoipH!B');
        Cell('oq', 'q', '', true, 'ipH+H+q+oip+H+q+.');
        Cell('oo', 'C', 'T', false, 'ipHCoipH!B');
        Cell('oo', 'C', '', true, 'ipH+Cip+oip+H+oip+.');
        Cell('oU', 'C', 'T', false, 'ipHCoipH!B');
        Cell('oU', 'C', '', true, 'ipH+Cip+oip+H+U+.');
        Cell('oX', 'C', 'T', false, 'ipHCoiprX.');
        Cell('oX', 'C', '', true, 'ipH+Cip+oip+rX-.');
        Cell('oS', 'C', 'T', false, 'ipHCoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', 'C', '', true, 'ipH+Cip+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', 'C', 'T', false, 'ipHCoipH!B');
        Cell('oq', 'C', '', true, 'ipH+Cip+oip+H+q+.');
        Cell('oo', '1', 'T', false, 'ipH1oipH!B');
        Cell('oo', '1', '', true, 'ipH+1+oip+H+oip+.');
        Cell('oU', '1', 'T', false, 'ipH1oipH!B');
        Cell('oU', '1', '', true, 'ipH+1+oip+H+U+.');
        Cell('oX', '1', 'T', false, 'ipH1oiprX.');
        Cell('oX', '1', '', true, 'ipH+1+oip+rX-.');
        Cell('oS', '1', 'T', false, 'ipH1oip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', '1', '', true, 'ipH+1+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', '1', 'T', false, 'ipH1oipH!B');
        Cell('oq', '1', '', true, 'ipH+1+oip+H+q+.');
        Cell('oo', '0', 'T', false, 'ipH0oipH!B');
        Cell('oo', '0', '', true, 'ipH+0-oip+H+oip+.');
        Cell('oU', '0', 'T', false, 'ipH0oipH!B');
        Cell('oU', '0', '', true, 'ipH+0-oip+H+U+.');
        Cell('oX', '0', 'T', false, 'ipH0oiprX.');
        Cell('oX', '0', '', true, 'ipH+0-oip+rX-.');
        Cell('oS', '0', 'T', false, 'ipH0oip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('oS', '0', '', true, 'ipH+0-oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oq', '0', 'T', false, 'ipH0oipH!B');
        Cell('oq', '0', '', true, 'ipH+0-oip+H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Back_4()
    begin
        Cell('qo', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('qo', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be r+H+oip+.');
        Cell('qU', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('qU', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be r+H+U+.');
        Cell('qX', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be rrX.');
        Cell('qX', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be r+rX-.');
        Cell('qS', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be r+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qq', 'S', 'T', false, 'ipH!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('qq', 'S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be r+H+q+.');
        Cell('qo', 'X', 'T', false, 'ipHrXq!R');
        Cell('qo', 'X', '', true, 'ipH+rX-q-!Rip+');
        Cell('qU', 'X', 'T', false, 'ipHrXq!R');
        Cell('qU', 'X', '', true, 'ipH+rX-q-!Rip+');
        Cell('qX', 'X', 'T', false, 'ipHrXq!R');
        Cell('qX', 'X', '', true, 'ipH+rX-q-!R-');
        Cell('qS', 'X', 'T', false, 'ipHrXq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', 'X', '', true, 'ipH+rX-q-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('qq', 'X', 'T', false, 'ipHrXqH!B');
        Cell('qq', 'X', '', true, 'ipH+rX-q-H+q+.');
        Cell('qo', 'W', 'T', false, 'ipHrWq!R');
        Cell('qo', 'W', '', true, 'ipH+rW-q-!Rip+');
        Cell('qU', 'W', 'T', false, 'ipHrWq!R');
        Cell('qU', 'W', '', true, 'ipH+rW-q-!Rip+');
        Cell('qX', 'W', 'T', false, 'ipHrWq!R');
        Cell('qX', 'W', '', true, 'ipH+rW-q-!R-');
        Cell('qS', 'W', 'T', false, 'ipHrWq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', 'W', '', true, 'ipH+rW-q-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('qq', 'W', 'T', false, 'ipHrWqH!B');
        Cell('qq', 'W', '', true, 'ipH+rW-q-H+q+.');
        Cell('qo', 'U', 'T', false, 'ipHHUqH!B');
        Cell('qo', 'U', '', true, 'ipH+H+U+q+H+oip+.');
        Cell('qU', 'U', 'T', false, 'ipHHUqH!B');
        Cell('qU', 'U', '', true, 'ipH+H+U+q+H+U+.');
        Cell('qX', 'U', 'T', false, 'ipHHUqrX.');
        Cell('qX', 'U', '', true, 'ipH+H+U+q+rX-.');
        Cell('qS', 'U', 'T', false, 'ipHHUq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', 'U', '', true, 'ipH+H+U+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qq', 'U', 'T', false, 'ipHHUqH!B');
        Cell('qq', 'U', '', true, 'ipH+H+U+q+H+q+.');
        Cell('qo', 'o', 'T', false, 'ipHHoqH!B');
        Cell('qo', 'o', '', true, 'ipH+H+oip+q+H+oip+.');
        Cell('qU', 'o', 'T', false, 'ipHHoqH!B');
        Cell('qU', 'o', '', true, 'ipH+H+oip+q+H+U+.');
        Cell('qX', 'o', 'T', false, 'ipHHoqrX.');
        Cell('qX', 'o', '', true, 'ipH+H+oip+q+rX-.');
        Cell('qS', 'o', 'T', false, 'ipHHoq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', 'o', '', true, 'ipH+H+oip+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qq', 'o', 'T', false, 'ipHHoqH!B');
        Cell('qq', 'o', '', true, 'ipH+H+oip+q+H+q+.');
        Cell('qo', 'q', 'T', false, 'ipHHqqH!B');
        Cell('qo', 'q', '', true, 'ipH+H+q+q+H+oip+.');
        Cell('qU', 'q', 'T', false, 'ipHHqqH!B');
        Cell('qU', 'q', '', true, 'ipH+H+q+q+H+U+.');
        Cell('qX', 'q', 'T', false, 'ipHHqqrX.');
        Cell('qX', 'q', '', true, 'ipH+H+q+q+rX-.');
        Cell('qS', 'q', 'T', false, 'ipHHqq!Report 95011 is a processing-only report. Output cannot be r');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Back_5()
    begin
        Cell('qo', 'C', 'T', false, 'ipHCqH!B');
        Cell('qo', 'C', '', true, 'ipH+Cip+q+H+oip+.');
        Cell('qU', 'C', 'T', false, 'ipHCqH!B');
        Cell('qU', 'C', '', true, 'ipH+Cip+q+H+U+.');
        Cell('qX', 'C', 'T', false, 'ipHCqrX.');
        Cell('qX', 'C', '', true, 'ipH+Cip+q+rX-.');
        Cell('qS', 'C', 'T', false, 'ipHCq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', 'C', '', true, 'ipH+Cip+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qq', 'C', 'T', false, 'ipHCqH!B');
        Cell('qq', 'C', '', true, 'ipH+Cip+q+H+q+.');
        Cell('qo', '1', 'T', false, 'ipH1qH!B');
        Cell('qo', '1', '', true, 'ipH+1+q+H+oip+.');
        Cell('qU', '1', 'T', false, 'ipH1qH!B');
        Cell('qU', '1', '', true, 'ipH+1+q+H+U+.');
        Cell('qX', '1', 'T', false, 'ipH1qrX.');
        Cell('qX', '1', '', true, 'ipH+1+q+rX-.');
        Cell('qS', '1', 'T', false, 'ipH1q!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', '1', '', true, 'ipH+1+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qq', '1', 'T', false, 'ipH1qH!B');
        Cell('qq', '1', '', true, 'ipH+1+q+H+q+.');
        Cell('qo', '0', 'T', false, 'ipH0qro.');
        Cell('qo', '0', '', true, 'ipH+0-q-roip+.');
        Cell('qU', '0', 'T', false, 'ipH0qrU.');
        Cell('qU', '0', '', true, 'ipH+0-q-rU-.');
        Cell('qX', '0', 'T', false, 'ipH0qrX.');
        Cell('qX', '0', '', true, 'ipH+0-q-rX-.');
        Cell('qS', '0', 'T', false, 'ipH0q!Report 95011 is a processing-only report. Output cannot be r');
        Cell('qS', '0', '', true, 'ipH+0-q-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('qq', '0', 'T', false, 'ipH0qH!B');
        Cell('qq', '0', '', true, 'ipH+0-q-H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_1()
    begin
        Cell('1Xo', '', '', true, 'ip1+rX-!Rip+');
        Cell('1Xo', '', 'T', false, 'ip1rX!R');
        Cell('1XU', '', '', true, 'ip1+rX-!Rip+');
        Cell('1XU', '', 'T', false, 'ip1rX!R');
        Cell('1XX', '', '', true, 'ip1+rX-!R-');
        Cell('1XW', '', '', true, 'ip1+rX-!R-');
        Cell('1XS', '', '', true, 'ip1+rX-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('1Xq', '', '', true, 'ip1+rX-H+q+.');
        Cell('1Wo', '', '', true, 'ip1+rW-!Rip+');
        Cell('1Wo', '', 'T', false, 'ip1rW!R');
        Cell('1WU', '', '', true, 'ip1+rW-!Rip+');
        Cell('1WU', '', 'T', false, 'ip1rW!R');
        Cell('1WX', '', '', true, 'ip1+rW-!R-');
        Cell('1WW', '', '', true, 'ip1+rW-!R-');
        Cell('1WS', '', '', true, 'ip1+rW-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('1Wq', '', '', true, 'ip1+rW-H+q+.');
        Cell('1So', '', '', true, 'ip1+!Report 95011 is a processing-only report. Output cannot be r+H+oip+.');
        Cell('1So', '', 'T', false, 'ip1!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('1SU', '', '', true, 'ip1+!Report 95011 is a processing-only report. Output cannot be r+H+U+.');
        Cell('1SU', '', 'T', false, 'ip1!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('1SX', '', '', true, 'ip1+!Report 95011 is a processing-only report. Output cannot be r+rX-.');
        Cell('1SW', '', '', true, 'ip1+!Report 95011 is a processing-only report. Output cannot be r+rW-.');
        Cell('1SS', '', '', true, 'ip1+!Report 95011 is a processing-only report. Output cannot be r+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('1Sq', '', '', true, 'ip1+!Report 95011 is a processing-only report. Output cannot be r+H+q+.');
        Cell('1qo', '', '', true, 'ip1+H+q+H+oip+.');
        Cell('1qo', '', 'T', false, 'ip1HqH!B');
        Cell('1qU', '', '', true, 'ip1+H+q+H+U+.');
        Cell('1qU', '', 'T', false, 'ip1HqH!B');
        Cell('1qX', '', '', true, 'ip1+H+q+rX-.');
        Cell('1qW', '', '', true, 'ip1+H+q+rW-.');
        Cell('1qS', '', '', true, 'ip1+H+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('1qq', '', '', true, 'ip1+H+q+H+q+.');
        Cell('1oo', '', '', true, 'ip1+H+oip+H+oip+.');
        Cell('1oo', '', 'T', false, 'ip1HoipH!B');
        Cell('1oU', '', '', true, 'ip1+H+oip+H+U+.');
        Cell('1oU', '', 'T', false, 'ip1HoipH!B');
        Cell('1oX', '', '', true, 'ip1+H+oip+rX-.');
        Cell('1oW', '', '', true, 'ip1+H+oip+rW-.');
        Cell('1oS', '', '', true, 'ip1+H+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('1oq', '', '', true, 'ip1+H+oip+H+q+.');
        Cell('1Uo', '', '', true, 'ip1+H+U+H+oip+.');
        Cell('1Uo', '', 'T', false, 'ip1HUH!B');
        Cell('1UU', '', '', true, 'ip1+H+U+H+U+.');
        Cell('1UU', '', 'T', false, 'ip1HUH!B');
        Cell('1UX', '', '', true, 'ip1+H+U+rX-.');
        Cell('1UW', '', '', true, 'ip1+H+U+rW-.');
        Cell('1US', '', '', true, 'ip1+H+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('1Uq', '', '', true, 'ip1+H+U+H+q+.');
        Cell('0Xo', '', '', true, 'ip0-rX-!Rip+');
        Cell('0Xo', '', 'T', false, 'ip0rX!R');
        Cell('0XU', '', '', true, 'ip0-rX-!Rip+');
        Cell('0XU', '', 'T', false, 'ip0rX!R');
        Cell('0XX', '', '', true, 'ip0-rX-!R-');
        Cell('0XW', '', '', true, 'ip0-rX-!R-');
        Cell('0XS', '', '', true, 'ip0-rX-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('0Xq', '', '', true, 'ip0-rX-H+q+.');
        Cell('0Wo', '', '', true, 'ip0-rW-!Rip+');
        Cell('0Wo', '', 'T', false, 'ip0rW!R');
        Cell('0WU', '', '', true, 'ip0-rW-!Rip+');
        Cell('0WU', '', 'T', false, 'ip0rW!R');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_2()
    begin
        Cell('0WX', '', '', true, 'ip0-rW-!R-');
        Cell('0WW', '', '', true, 'ip0-rW-!R-');
        Cell('0WS', '', '', true, 'ip0-rW-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('0Wq', '', '', true, 'ip0-rW-H+q+.');
        Cell('0So', '', '', true, 'ip0-!Report 95011 is a processing-only report. Output cannot be r-roip+.');
        Cell('0So', '', 'T', false, 'ip0!Report 95011 is a processing-only report. Output cannot be rro.');
        Cell('0SU', '', '', true, 'ip0-!Report 95011 is a processing-only report. Output cannot be r-rU-.');
        Cell('0SU', '', 'T', false, 'ip0!Report 95011 is a processing-only report. Output cannot be rrU.');
        Cell('0SX', '', '', true, 'ip0-!Report 95011 is a processing-only report. Output cannot be r-rX-.');
        Cell('0SW', '', '', true, 'ip0-!Report 95011 is a processing-only report. Output cannot be r-rW-.');
        Cell('0SS', '', '', true, 'ip0-!Report 95011 is a processing-only report. Output cannot be r-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('0Sq', '', '', true, 'ip0-!Report 95011 is a processing-only report. Output cannot be r-H+q+.');
        Cell('0qo', '', '', true, 'ip0-H+q+H+oip+.');
        Cell('0qo', '', 'T', false, 'ip0HqH!B');
        Cell('0qU', '', '', true, 'ip0-H+q+H+U+.');
        Cell('0qU', '', 'T', false, 'ip0HqH!B');
        Cell('0qX', '', '', true, 'ip0-H+q+rX-.');
        Cell('0qW', '', '', true, 'ip0-H+q+rW-.');
        Cell('0qS', '', '', true, 'ip0-H+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('0qq', '', '', true, 'ip0-H+q+H+q+.');
        Cell('0oo', '', '', true, 'ip0-roip+H+oip+.');
        Cell('0oo', '', 'T', false, 'ip0roipH!B');
        Cell('0oU', '', '', true, 'ip0-roip+H+U+.');
        Cell('0oU', '', 'T', false, 'ip0roipH!B');
        Cell('0oX', '', '', true, 'ip0-roip+rX-.');
        Cell('0oW', '', '', true, 'ip0-roip+rW-.');
        Cell('0oS', '', '', true, 'ip0-roip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('0oq', '', '', true, 'ip0-roip+H+q+.');
        Cell('0Uo', '', '', true, 'ip0-rU-!Rip+');
        Cell('0Uo', '', 'T', false, 'ip0rU!R');
        Cell('0UU', '', '', true, 'ip0-rU-!Rip+');
        Cell('0UU', '', 'T', false, 'ip0rU!R');
        Cell('0UX', '', '', true, 'ip0-rU-!R-');
        Cell('0UW', '', '', true, 'ip0-rU-!R-');
        Cell('0US', '', '', true, 'ip0-rU-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('0Uq', '', '', true, 'ip0-rU-H+q+.');
        Cell('XXo', '', '', true, 'iprX-!R-!Rip+');
        Cell('XXo', '', 'T', false, 'iprX!R!R');
        Cell('XXU', '', '', true, 'iprX-!R-!Rip+');
        Cell('XXU', '', 'T', false, 'iprX!R!R');
        Cell('XXX', '', '', true, 'iprX-!R-!R-');
        Cell('XXW', '', '', true, 'iprX-!R-!R-');
        Cell('XXS', '', '', true, 'iprX-!R-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('XXq', '', '', true, 'iprX-!R-H+q+.');
        Cell('XWo', '', '', true, 'iprX-!R-!Rip+');
        Cell('XWo', '', 'T', false, 'iprX!R!R');
        Cell('XWU', '', '', true, 'iprX-!R-!Rip+');
        Cell('XWU', '', 'T', false, 'iprX!R!R');
        Cell('XWX', '', '', true, 'iprX-!R-!R-');
        Cell('XWW', '', '', true, 'iprX-!R-!R-');
        Cell('XWS', '', '', true, 'iprX-!R-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('XWq', '', '', true, 'iprX-!R-H+q+.');
        Cell('XSo', '', '', true, 'iprX-!Report 95011 is a processing-only report. Output cannot be r-!Rip+');
        Cell('XSo', '', 'T', false, 'iprX!Report 95011 is a processing-only report. Output cannot be r!R');
        Cell('XSU', '', '', true, 'iprX-!Report 95011 is a processing-only report. Output cannot be r-!Rip+');
        Cell('XSU', '', 'T', false, 'iprX!Report 95011 is a processing-only report. Output cannot be r!R');
        Cell('XSX', '', '', true, 'iprX-!Report 95011 is a processing-only report. Output cannot be r-!R-');
        Cell('XSW', '', '', true, 'iprX-!Report 95011 is a processing-only report. Output cannot be r-!R-');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_3()
    begin
        Cell('Xqo', '', '', true, 'iprX-H+q+H+oip+.');
        Cell('Xqo', '', 'T', false, 'iprXHqH!B');
        Cell('XqU', '', '', true, 'iprX-H+q+H+U+.');
        Cell('XqU', '', 'T', false, 'iprXHqH!B');
        Cell('XqX', '', '', true, 'iprX-H+q+!R-');
        Cell('XqW', '', '', true, 'iprX-H+q+!R-');
        Cell('XqS', '', '', true, 'iprX-H+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Xqq', '', '', true, 'iprX-H+q+H+q+.');
        Cell('Xoo', '', '', true, 'iprX-!Rip+H+oip+.');
        Cell('Xoo', '', 'T', false, 'iprX!RipH!B');
        Cell('XoU', '', '', true, 'iprX-!Rip+H+U+.');
        Cell('XoU', '', 'T', false, 'iprX!RipH!B');
        Cell('XoX', '', '', true, 'iprX-!Rip+rX-.');
        Cell('XoW', '', '', true, 'iprX-!Rip+rW-.');
        Cell('XoS', '', '', true, 'iprX-!Rip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Xoq', '', '', true, 'iprX-!Rip+H+q+.');
        Cell('XUo', '', '', true, 'iprX-!Rip+H+oip+.');
        Cell('XUo', '', 'T', false, 'iprX!RipH!B');
        Cell('XUU', '', '', true, 'iprX-!Rip+H+U+.');
        Cell('XUU', '', 'T', false, 'iprX!RipH!B');
        Cell('XUX', '', '', true, 'iprX-!Rip+rX-.');
        Cell('XUW', '', '', true, 'iprX-!Rip+rW-.');
        Cell('XUS', '', '', true, 'iprX-!Rip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('XUq', '', '', true, 'iprX-!Rip+H+q+.');
        Cell('WXo', '', '', true, 'iprW-!R-!Rip+');
        Cell('WXo', '', 'T', false, 'iprW!R!R');
        Cell('WXU', '', '', true, 'iprW-!R-!Rip+');
        Cell('WXU', '', 'T', false, 'iprW!R!R');
        Cell('WXX', '', '', true, 'iprW-!R-!R-');
        Cell('WXW', '', '', true, 'iprW-!R-!R-');
        Cell('WXS', '', '', true, 'iprW-!R-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('WXq', '', '', true, 'iprW-!R-H+q+.');
        Cell('WWo', '', '', true, 'iprW-!R-!Rip+');
        Cell('WWo', '', 'T', false, 'iprW!R!R');
        Cell('WWU', '', '', true, 'iprW-!R-!Rip+');
        Cell('WWU', '', 'T', false, 'iprW!R!R');
        Cell('WWX', '', '', true, 'iprW-!R-!R-');
        Cell('WWW', '', '', true, 'iprW-!R-!R-');
        Cell('WWS', '', '', true, 'iprW-!R-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('WWq', '', '', true, 'iprW-!R-H+q+.');
        Cell('WSo', '', '', true, 'iprW-!Report 95011 is a processing-only report. Output cannot be r-!Rip+');
        Cell('WSo', '', 'T', false, 'iprW!Report 95011 is a processing-only report. Output cannot be r!R');
        Cell('WSU', '', '', true, 'iprW-!Report 95011 is a processing-only report. Output cannot be r-!Rip+');
        Cell('WSU', '', 'T', false, 'iprW!Report 95011 is a processing-only report. Output cannot be r!R');
        Cell('WSX', '', '', true, 'iprW-!Report 95011 is a processing-only report. Output cannot be r-!R-');
        Cell('WSW', '', '', true, 'iprW-!Report 95011 is a processing-only report. Output cannot be r-!R-');
        Cell('WSS', '', '', true, 'iprW-!Report 95011 is a processing-only report. Output cannot be r-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('WSq', '', '', true, 'iprW-!Report 95011 is a processing-only report. Output cannot be r-H+q+.');
        Cell('Wqo', '', '', true, 'iprW-H+q+H+oip+.');
        Cell('Wqo', '', 'T', false, 'iprWHqH!B');
        Cell('WqU', '', '', true, 'iprW-H+q+H+U+.');
        Cell('WqU', '', 'T', false, 'iprWHqH!B');
        Cell('WqX', '', '', true, 'iprW-H+q+!R-');
        Cell('WqW', '', '', true, 'iprW-H+q+!R-');
        Cell('WqS', '', '', true, 'iprW-H+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Wqq', '', '', true, 'iprW-H+q+H+q+.');
        Cell('Woo', '', '', true, 'iprW-!Rip+H+oip+.');
        Cell('Woo', '', 'T', false, 'iprW!RipH!B');
        Cell('WoU', '', '', true, 'iprW-!Rip+H+U+.');
        Cell('WoU', '', 'T', false, 'iprW!RipH!B');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_4()
    begin
        Cell('WoX', '', '', true, 'iprW-!Rip+rX-.');
        Cell('WoW', '', '', true, 'iprW-!Rip+rW-.');
        Cell('WoS', '', '', true, 'iprW-!Rip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Woq', '', '', true, 'iprW-!Rip+H+q+.');
        Cell('WUo', '', '', true, 'iprW-!Rip+H+oip+.');
        Cell('WUo', '', 'T', false, 'iprW!RipH!B');
        Cell('WUU', '', '', true, 'iprW-!Rip+H+U+.');
        Cell('WUU', '', 'T', false, 'iprW!RipH!B');
        Cell('WUX', '', '', true, 'iprW-!Rip+rX-.');
        Cell('WUW', '', '', true, 'iprW-!Rip+rW-.');
        Cell('WUS', '', '', true, 'iprW-!Rip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('WUq', '', '', true, 'iprW-!Rip+H+q+.');
        Cell('SXo', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rX-!Rip+');
        Cell('SXo', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rrX!R');
        Cell('SXU', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rX-!Rip+');
        Cell('SXU', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rrX!R');
        Cell('SXX', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rX-!R-');
        Cell('SXW', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rX-!R-');
        Cell('SXS', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rX-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('SXq', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rX-H+q+.');
        Cell('SWo', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rW-!Rip+');
        Cell('SWo', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rrW!R');
        Cell('SWU', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rW-!Rip+');
        Cell('SWU', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be rrW!R');
        Cell('SWX', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rW-!R-');
        Cell('SWW', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rW-!R-');
        Cell('SWS', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rW-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('SWq', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+rW-H+q+.');
        Cell('SSo', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+!Report 95011 is a processing-only report. Output cannot be r+H+oip+.');
        Cell('SSo', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('SSU', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+!Report 95011 is a processing-only report. Output cannot be r+H+U+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_5()
    begin
        Cell('qXo', '', '', true, 'ipH+q+rX-!Rip+');
        Cell('qXo', '', 'T', false, 'ipHqrX!R');
        Cell('qXU', '', '', true, 'ipH+q+rX-!Rip+');
        Cell('qXU', '', 'T', false, 'ipHqrX!R');
        Cell('qXX', '', '', true, 'ipH+q+rX-!R-');
        Cell('qXW', '', '', true, 'ipH+q+rX-!R-');
        Cell('qXS', '', '', true, 'ipH+q+rX-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('qXq', '', '', true, 'ipH+q+rX-H+q+.');
        Cell('qWo', '', '', true, 'ipH+q+rW-!Rip+');
        Cell('qWo', '', 'T', false, 'ipHqrW!R');
        Cell('qWU', '', '', true, 'ipH+q+rW-!Rip+');
        Cell('qWU', '', 'T', false, 'ipHqrW!R');
        Cell('qWX', '', '', true, 'ipH+q+rW-!R-');
        Cell('qWW', '', '', true, 'ipH+q+rW-!R-');
        Cell('qWS', '', '', true, 'ipH+q+rW-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('qWq', '', '', true, 'ipH+q+rW-H+q+.');
        Cell('qSo', '', '', true, 'ipH+q+!Report 95011 is a processing-only report. Output cannot be r+H+oip+.');
        Cell('qSo', '', 'T', false, 'ipHq!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('qSU', '', '', true, 'ipH+q+!Report 95011 is a processing-only report. Output cannot be r+H+U+.');
        Cell('qSU', '', 'T', false, 'ipHq!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('qSX', '', '', true, 'ipH+q+!Report 95011 is a processing-only report. Output cannot be r+rX-.');
        Cell('qSW', '', '', true, 'ipH+q+!Report 95011 is a processing-only report. Output cannot be r+rW-.');
        Cell('qSS', '', '', true, 'ipH+q+!Report 95011 is a processing-only report. Output cannot be r+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qSq', '', '', true, 'ipH+q+!Report 95011 is a processing-only report. Output cannot be r+H+q+.');
        Cell('qqo', '', '', true, 'ipH+q+H+q+H+oip+.');
        Cell('qqo', '', 'T', false, 'ipHqHqH!B');
        Cell('qqU', '', '', true, 'ipH+q+H+q+H+U+.');
        Cell('qqU', '', 'T', false, 'ipHqHqH!B');
        Cell('qqX', '', '', true, 'ipH+q+H+q+rX-.');
        Cell('qqW', '', '', true, 'ipH+q+H+q+rW-.');
        Cell('qqS', '', '', true, 'ipH+q+H+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qqq', '', '', true, 'ipH+q+H+q+H+q+.');
        Cell('qoo', '', '', true, 'ipH+q+H+oip+H+oip+.');
        Cell('qoo', '', 'T', false, 'ipHqHoipH!B');
        Cell('qoU', '', '', true, 'ipH+q+H+oip+H+U+.');
        Cell('qoU', '', 'T', false, 'ipHqHoipH!B');
        Cell('qoX', '', '', true, 'ipH+q+H+oip+rX-.');
        Cell('qoW', '', '', true, 'ipH+q+H+oip+rW-.');
        Cell('qoS', '', '', true, 'ipH+q+H+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qoq', '', '', true, 'ipH+q+H+oip+H+q+.');
        Cell('qUo', '', '', true, 'ipH+q+H+U+H+oip+.');
        Cell('qUo', '', 'T', false, 'ipHqHUH!B');
        Cell('qUU', '', '', true, 'ipH+q+H+U+H+U+.');
        Cell('qUU', '', 'T', false, 'ipHqHUH!B');
        Cell('qUX', '', '', true, 'ipH+q+H+U+rX-.');
        Cell('qUW', '', '', true, 'ipH+q+H+U+rW-.');
        Cell('qUS', '', '', true, 'ipH+q+H+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('qUq', '', '', true, 'ipH+q+H+U+H+q+.');
        Cell('oXo', '', '', true, 'ipH+oip+rX-!Rip+');
        Cell('oXo', '', 'T', false, 'ipHoiprX!R');
        Cell('oXU', '', '', true, 'ipH+oip+rX-!Rip+');
        Cell('oXU', '', 'T', false, 'ipHoiprX!R');
        Cell('oXX', '', '', true, 'ipH+oip+rX-!R-');
        Cell('oXW', '', '', true, 'ipH+oip+rX-!R-');
        Cell('oXS', '', '', true, 'ipH+oip+rX-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('oXq', '', '', true, 'ipH+oip+rX-H+q+.');
        Cell('oWo', '', '', true, 'ipH+oip+rW-!Rip+');
        Cell('oWo', '', 'T', false, 'ipHoiprW!R');
        Cell('oWU', '', '', true, 'ipH+oip+rW-!Rip+');
        Cell('oWU', '', 'T', false, 'ipHoiprW!R');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_6()
    begin
        Cell('oWX', '', '', true, 'ipH+oip+rW-!R-');
        Cell('oWW', '', '', true, 'ipH+oip+rW-!R-');
        Cell('oWS', '', '', true, 'ipH+oip+rW-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('oWq', '', '', true, 'ipH+oip+rW-H+q+.');
        Cell('oSo', '', '', true, 'ipH+oip+!Report 95011 is a processing-only report. Output cannot be r+H+oip+.');
        Cell('oSo', '', 'T', false, 'ipHoip!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('oSU', '', '', true, 'ipH+oip+!Report 95011 is a processing-only report. Output cannot be r+H+U+.');
        Cell('oSU', '', 'T', false, 'ipHoip!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('oSX', '', '', true, 'ipH+oip+!Report 95011 is a processing-only report. Output cannot be r+rX-.');
        Cell('oSW', '', '', true, 'ipH+oip+!Report 95011 is a processing-only report. Output cannot be r+rW-.');
        Cell('oSS', '', '', true, 'ipH+oip+!Report 95011 is a processing-only report. Output cannot be r+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oSq', '', '', true, 'ipH+oip+!Report 95011 is a processing-only report. Output cannot be r+H+q+.');
        Cell('oqo', '', '', true, 'ipH+oip+H+q+H+oip+.');
        Cell('oqo', '', 'T', false, 'ipHoipHqH!B');
        Cell('oqU', '', '', true, 'ipH+oip+H+q+H+U+.');
        Cell('oqU', '', 'T', false, 'ipHoipHqH!B');
        Cell('oqX', '', '', true, 'ipH+oip+H+q+rX-.');
        Cell('oqW', '', '', true, 'ipH+oip+H+q+rW-.');
        Cell('oqS', '', '', true, 'ipH+oip+H+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oqq', '', '', true, 'ipH+oip+H+q+H+q+.');
        Cell('ooo', '', '', true, 'ipH+oip+H+oip+H+oip+.');
        Cell('ooo', '', 'T', false, 'ipHoipHoipH!B');
        Cell('ooU', '', '', true, 'ipH+oip+H+oip+H+U+.');
        Cell('ooU', '', 'T', false, 'ipHoipHoipH!B');
        Cell('ooX', '', '', true, 'ipH+oip+H+oip+rX-.');
        Cell('ooW', '', '', true, 'ipH+oip+H+oip+rW-.');
        Cell('ooS', '', '', true, 'ipH+oip+H+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('ooq', '', '', true, 'ipH+oip+H+oip+H+q+.');
        Cell('oUo', '', '', true, 'ipH+oip+H+U+H+oip+.');
        Cell('oUo', '', 'T', false, 'ipHoipHUH!B');
        Cell('oUU', '', '', true, 'ipH+oip+H+U+H+U+.');
        Cell('oUU', '', 'T', false, 'ipHoipHUH!B');
        Cell('oUX', '', '', true, 'ipH+oip+H+U+rX-.');
        Cell('oUW', '', '', true, 'ipH+oip+H+U+rW-.');
        Cell('oUS', '', '', true, 'ipH+oip+H+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('oUq', '', '', true, 'ipH+oip+H+U+H+q+.');
        Cell('UXo', '', '', true, 'ipH+U+rX-!Rip+');
        Cell('UXo', '', 'T', false, 'ipHUrX!R');
        Cell('UXU', '', '', true, 'ipH+U+rX-!Rip+');
        Cell('UXU', '', 'T', false, 'ipHUrX!R');
        Cell('UXX', '', '', true, 'ipH+U+rX-!R-');
        Cell('UXW', '', '', true, 'ipH+U+rX-!R-');
        Cell('UXS', '', '', true, 'ipH+U+rX-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('UXq', '', '', true, 'ipH+U+rX-H+q+.');
        Cell('UWo', '', '', true, 'ipH+U+rW-!Rip+');
        Cell('UWo', '', 'T', false, 'ipHUrW!R');
        Cell('UWU', '', '', true, 'ipH+U+rW-!Rip+');
        Cell('UWU', '', 'T', false, 'ipHUrW!R');
        Cell('UWX', '', '', true, 'ipH+U+rW-!R-');
        Cell('UWW', '', '', true, 'ipH+U+rW-!R-');
        Cell('UWS', '', '', true, 'ipH+U+rW-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('UWq', '', '', true, 'ipH+U+rW-H+q+.');
        Cell('USo', '', '', true, 'ipH+U+!Report 95011 is a processing-only report. Output cannot be r+H+oip+.');
        Cell('USo', '', 'T', false, 'ipHU!Report 95011 is a processing-only report. Output cannot be rH!B');
        Cell('USU', '', '', true, 'ipH+U+!Report 95011 is a processing-only report. Output cannot be r+H+U+.');
        Cell('USU', '', 'T', false, 'ipHU!Report 95011 is a processing-only report. Output cannot be rH!B');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_7()
    begin
        Cell('Uqo', '', '', true, 'ipH+U+H+q+H+oip+.');
        Cell('Uqo', '', 'T', false, 'ipHUHqH!B');
        Cell('UqU', '', '', true, 'ipH+U+H+q+H+U+.');
        Cell('UqU', '', 'T', false, 'ipHUHqH!B');
        Cell('UqX', '', '', true, 'ipH+U+H+q+rX-.');
        Cell('UqW', '', '', true, 'ipH+U+H+q+rW-.');
        Cell('UqS', '', '', true, 'ipH+U+H+q+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Uqq', '', '', true, 'ipH+U+H+q+H+q+.');
        Cell('Uoo', '', '', true, 'ipH+U+H+oip+H+oip+.');
        Cell('Uoo', '', 'T', false, 'ipHUHoipH!B');
        Cell('UoU', '', '', true, 'ipH+U+H+oip+H+U+.');
        Cell('UoU', '', 'T', false, 'ipHUHoipH!B');
        Cell('UoX', '', '', true, 'ipH+U+H+oip+rX-.');
        Cell('UoW', '', '', true, 'ipH+U+H+oip+rW-.');
        Cell('UoS', '', '', true, 'ipH+U+H+oip+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('Uoq', '', '', true, 'ipH+U+H+oip+H+q+.');
        Cell('UUo', '', '', true, 'ipH+U+H+U+H+oip+.');
        Cell('UUo', '', 'T', false, 'ipHUHUH!B');
        Cell('UUU', '', '', true, 'ipH+U+H+U+H+U+.');
        Cell('UUU', '', 'T', false, 'ipHUHUH!B');
        Cell('UUX', '', '', true, 'ipH+U+H+U+rX-.');
        Cell('UUW', '', '', true, 'ipH+U+H+U+rW-.');
        Cell('UUS', '', '', true, 'ipH+U+H+U+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('UUq', '', '', true, 'ipH+U+H+U+H+q+.');
        Cell('X1o', '', '', true, 'iprX-1+H+oip+.');
        Cell('X1o', '', 'T', false, 'iprX1H!B');
        Cell('X1U', '', '', true, 'iprX-1+H+U+.');
        Cell('X1U', '', 'T', false, 'iprX1H!B');
        Cell('X1X', '', '', true, 'iprX-1+!R-');
        Cell('X1W', '', '', true, 'iprX-1+!R-');
        Cell('X1S', '', '', true, 'iprX-1+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('X1q', '', '', true, 'iprX-1+H+q+.');
        Cell('X0o', '', '', true, 'iprX-0-!Rip+');
        Cell('X0o', '', 'T', false, 'iprX0!R');
        Cell('X0U', '', '', true, 'iprX-0-!Rip+');
        Cell('X0U', '', 'T', false, 'iprX0!R');
        Cell('X0X', '', '', true, 'iprX-0-!R-');
        Cell('X0W', '', '', true, 'iprX-0-!R-');
        Cell('X0S', '', '', true, 'iprX-0-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('X0q', '', '', true, 'iprX-0-H+q+.');
        Cell('W1o', '', '', true, 'iprW-1+H+oip+.');
        Cell('W1o', '', 'T', false, 'iprW1H!B');
        Cell('W1U', '', '', true, 'iprW-1+H+U+.');
        Cell('W1U', '', 'T', false, 'iprW1H!B');
        Cell('W1X', '', '', true, 'iprW-1+!R-');
        Cell('W1W', '', '', true, 'iprW-1+!R-');
        Cell('W1S', '', '', true, 'iprW-1+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('W1q', '', '', true, 'iprW-1+H+q+.');
        Cell('W0o', '', '', true, 'iprW-0-!Rip+');
        Cell('W0o', '', 'T', false, 'iprW0!R');
        Cell('W0U', '', '', true, 'iprW-0-!Rip+');
        Cell('W0U', '', 'T', false, 'iprW0!R');
        Cell('W0X', '', '', true, 'iprW-0-!R-');
        Cell('W0W', '', '', true, 'iprW-0-!R-');
        Cell('W0S', '', '', true, 'iprW-0-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('W0q', '', '', true, 'iprW-0-H+q+.');
        Cell('S1o', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+1+H+oip+.');
        Cell('S1o', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r1H!B');
        Cell('S1U', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+1+H+U+.');
        Cell('S1U', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r1H!B');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Test3_8()
    begin
        Cell('S1X', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+1+rX-.');
        Cell('S1W', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+1+rW-.');
        Cell('S1S', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+1+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('S1q', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+1+H+q+.');
        Cell('S0o', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+0-roip+.');
        Cell('S0o', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r0ro.');
        Cell('S0U', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+0-rU-.');
        Cell('S0U', '', 'T', false, 'ip!Report 95011 is a processing-only report. Output cannot be r0rU.');
        Cell('S0X', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+0-rX-.');
        Cell('S0W', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+0-rW-.');
        Cell('S0S', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+0-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('S0q', '', '', true, 'ip!Report 95011 is a processing-only report. Output cannot be r+0-H+q+.');
        Cell('q1o', '', '', true, 'ipH+q+1+H+oip+.');
        Cell('q1o', '', 'T', false, 'ipHq1H!B');
        Cell('q1U', '', '', true, 'ipH+q+1+H+U+.');
        Cell('q1U', '', 'T', false, 'ipHq1H!B');
        Cell('q1X', '', '', true, 'ipH+q+1+rX-.');
        Cell('q1W', '', '', true, 'ipH+q+1+rW-.');
        Cell('q1S', '', '', true, 'ipH+q+1+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('q1q', '', '', true, 'ipH+q+1+H+q+.');
        Cell('q0o', '', '', true, 'ipH+q+0-roip+.');
        Cell('q0o', '', 'T', false, 'ipHq0ro.');
        Cell('q0U', '', '', true, 'ipH+q+0-rU-.');
        Cell('q0U', '', 'T', false, 'ipHq0rU.');
        Cell('q0X', '', '', true, 'ipH+q+0-rX-.');
        Cell('q0W', '', '', true, 'ipH+q+0-rW-.');
        Cell('q0S', '', '', true, 'ipH+q+0-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('q0q', '', '', true, 'ipH+q+0-H+q+.');
        Cell('o1o', '', '', true, 'ipH+oip+1+H+oip+.');
        Cell('o1o', '', 'T', false, 'ipHoip1H!B');
        Cell('o1U', '', '', true, 'ipH+oip+1+H+U+.');
        Cell('o1U', '', 'T', false, 'ipHoip1H!B');
        Cell('o1X', '', '', true, 'ipH+oip+1+rX-.');
        Cell('o1W', '', '', true, 'ipH+oip+1+rW-.');
        Cell('o1S', '', '', true, 'ipH+oip+1+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('o1q', '', '', true, 'ipH+oip+1+H+q+.');
        Cell('o0o', '', '', true, 'ipH+oip+0-roip+.');
        Cell('o0o', '', 'T', false, 'ipHoip0ro.');
        Cell('o0U', '', '', true, 'ipH+oip+0-rU-.');
        Cell('o0U', '', 'T', false, 'ipHoip0rU.');
        Cell('o0X', '', '', true, 'ipH+oip+0-rX-.');
        Cell('o0W', '', '', true, 'ipH+oip+0-rW-.');
        Cell('o0S', '', '', true, 'ipH+oip+0-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('o0q', '', '', true, 'ipH+oip+0-H+q+.');
        Cell('U1o', '', '', true, 'ipH+U+1+H+oip+.');
        Cell('U1o', '', 'T', false, 'ipHU1H!B');
        Cell('U1U', '', '', true, 'ipH+U+1+H+U+.');
        Cell('U1U', '', 'T', false, 'ipHU1H!B');
        Cell('U1X', '', '', true, 'ipH+U+1+rX-.');
        Cell('U1W', '', '', true, 'ipH+U+1+rW-.');
        Cell('U1S', '', '', true, 'ipH+U+1+!Report 95011 is a processing-only report. Output cannot be r+');
        Cell('U1q', '', '', true, 'ipH+U+1+H+q+.');
        Cell('U0o', '', '', true, 'ipH+U+0-roip+.');
        Cell('U0o', '', 'T', false, 'ipHU0ro.');
        Cell('U0U', '', '', true, 'ipH+U+0-rU-.');
        Cell('U0U', '', 'T', false, 'ipHU0rU.');
        Cell('U0X', '', '', true, 'ipH+U+0-rX-.');
        Cell('U0W', '', '', true, 'ipH+U+0-rW-.');
        Cell('U0S', '', '', true, 'ipH+U+0-!Report 95011 is a processing-only report. Output cannot be r-');
        Cell('U0q', '', '', true, 'ipH+U+0-H+q+.');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_1()
    begin
        Cell('n', '1Xo', '', true, 'ipH+1+rX-!Rip+');
        Cell('n', '1Xo', 'H', false, 'ipH1rX!R');
        Cell('n', '1XU', '', true, 'ipH+1+rX-!Rip+');
        Cell('n', '1XU', 'H', false, 'ipH1rX!R');
        Cell('n', '1XX', '', true, 'ipH+1+rX-!Rip+');
        Cell('n', '1XW', '', true, 'ipH+1+rX-!Rip+');
        Cell('n', '1XS', '', true, 'ipH+1+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1Xq', '', true, 'ipH+1+rX-H+q+nip+.');
        Cell('n', '1Wo', '', true, 'ipH+1+rW-!Rip+');
        Cell('n', '1Wo', 'H', false, 'ipH1rW!R');
        Cell('n', '1WU', '', true, 'ipH+1+rW-!Rip+');
        Cell('n', '1WU', 'H', false, 'ipH1rW!R');
        Cell('n', '1WX', '', true, 'ipH+1+rW-!Rip+');
        Cell('n', '1WW', '', true, 'ipH+1+rW-!Rip+');
        Cell('n', '1WS', '', true, 'ipH+1+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1Wq', '', true, 'ipH+1+rW-H+q+nip+.');
        Cell('n', '1So', '', true, 'ipH+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1So', 'H', false, 'ipH1!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '1SU', '', true, 'ipH+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1SU', 'H', false, 'ipH1!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '1SX', '', true, 'ipH+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1SW', '', true, 'ipH+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1SS', '', true, 'ipH+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1Sq', '', true, 'ipH+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1qo', '', true, 'ipH+1+H+q+H+oip+nip+.');
        Cell('n', '1qo', 'H', false, 'ipH1HqH!B');
        Cell('n', '1qU', '', true, 'ipH+1+H+q+H+U+nip+.');
        Cell('n', '1qU', 'H', false, 'ipH1HqH!B');
        Cell('n', '1qX', '', true, 'ipH+1+H+q+rX-nip+.');
        Cell('n', '1qW', '', true, 'ipH+1+H+q+rW-nip+.');
        Cell('n', '1qS', '', true, 'ipH+1+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1qq', '', true, 'ipH+1+H+q+H+q+nip+.');
        Cell('n', '1oo', '', true, 'ipH+1+H+oip+H+oip+nip+.');
        Cell('n', '1oo', 'H', false, 'ipH1HoipH!B');
        Cell('n', '1oU', '', true, 'ipH+1+H+oip+H+U+nip+.');
        Cell('n', '1oU', 'H', false, 'ipH1HoipH!B');
        Cell('n', '1oX', '', true, 'ipH+1+H+oip+rX-nip+.');
        Cell('n', '1oW', '', true, 'ipH+1+H+oip+rW-nip+.');
        Cell('n', '1oS', '', true, 'ipH+1+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1oq', '', true, 'ipH+1+H+oip+H+q+nip+.');
        Cell('n', '1Uo', '', true, 'ipH+1+H+U+H+oip+nip+.');
        Cell('n', '1Uo', 'H', false, 'ipH1HUH!B');
        Cell('n', '1UU', '', true, 'ipH+1+H+U+H+U+nip+.');
        Cell('n', '1UU', 'H', false, 'ipH1HUH!B');
        Cell('n', '1UX', '', true, 'ipH+1+H+U+rX-nip+.');
        Cell('n', '1UW', '', true, 'ipH+1+H+U+rW-nip+.');
        Cell('n', '1US', '', true, 'ipH+1+H+U+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '1Uq', '', true, 'ipH+1+H+U+H+q+nip+.');
        Cell('n', '0Xo', '', true, 'ipH+0-rX-!Rip+');
        Cell('n', '0Xo', 'H', false, 'ipH0rX!R');
        Cell('n', '0XU', '', true, 'ipH+0-rX-!Rip+');
        Cell('n', '0XU', 'H', false, 'ipH0rX!R');
        Cell('n', '0XX', '', true, 'ipH+0-rX-!Rip+');
        Cell('n', '0XW', '', true, 'ipH+0-rX-!Rip+');
        Cell('n', '0XS', '', true, 'ipH+0-rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0Xq', '', true, 'ipH+0-rX-H+q+nip+.');
        Cell('n', '0Wo', '', true, 'ipH+0-rW-!Rip+');
        Cell('n', '0Wo', 'H', false, 'ipH0rW!R');
        Cell('n', '0WU', '', true, 'ipH+0-rW-!Rip+');
        Cell('n', '0WU', 'H', false, 'ipH0rW!R');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_2()
    begin
        Cell('n', '0WX', '', true, 'ipH+0-rW-!Rip+');
        Cell('n', '0WW', '', true, 'ipH+0-rW-!Rip+');
        Cell('n', '0WS', '', true, 'ipH+0-rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0Wq', '', true, 'ipH+0-rW-H+q+nip+.');
        Cell('n', '0So', '', true, 'ipH+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0So', 'H', false, 'ipH0!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '0SU', '', true, 'ipH+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0SU', 'H', false, 'ipH0!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', '0SX', '', true, 'ipH+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0SW', '', true, 'ipH+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0SS', '', true, 'ipH+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0Sq', '', true, 'ipH+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0qo', '', true, 'ipH+0-H+q+H+oip+nip+.');
        Cell('n', '0qo', 'H', false, 'ipH0HqH!B');
        Cell('n', '0qU', '', true, 'ipH+0-H+q+H+U+nip+.');
        Cell('n', '0qU', 'H', false, 'ipH0HqH!B');
        Cell('n', '0qX', '', true, 'ipH+0-H+q+rX-nip+.');
        Cell('n', '0qW', '', true, 'ipH+0-H+q+rW-nip+.');
        Cell('n', '0qS', '', true, 'ipH+0-H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0qq', '', true, 'ipH+0-H+q+H+q+nip+.');
        Cell('n', '0oo', '', true, 'ipH+0-roip+H+oip+nip+.');
        Cell('n', '0oo', 'H', false, 'ipH0roipH!B');
        Cell('n', '0oU', '', true, 'ipH+0-roip+H+U+nip+.');
        Cell('n', '0oU', 'H', false, 'ipH0roipH!B');
        Cell('n', '0oX', '', true, 'ipH+0-roip+rX-nip+.');
        Cell('n', '0oW', '', true, 'ipH+0-roip+rW-nip+.');
        Cell('n', '0oS', '', true, 'ipH+0-roip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0oq', '', true, 'ipH+0-roip+H+q+nip+.');
        Cell('n', '0Uo', '', true, 'ipH+0-rU-!Rip+');
        Cell('n', '0Uo', 'H', false, 'ipH0rU!R');
        Cell('n', '0UU', '', true, 'ipH+0-rU-!Rip+');
        Cell('n', '0UU', 'H', false, 'ipH0rU!R');
        Cell('n', '0UX', '', true, 'ipH+0-rU-!Rip+');
        Cell('n', '0UW', '', true, 'ipH+0-rU-!Rip+');
        Cell('n', '0US', '', true, 'ipH+0-rU-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', '0Uq', '', true, 'ipH+0-rU-H+q+nip+.');
        Cell('n', 'XXo', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XXo', 'H', false, 'ipHrX!R');
        Cell('n', 'XXU', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XXU', 'H', false, 'ipHrX!R');
        Cell('n', 'XXX', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XXW', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XXS', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XXq', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XWo', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XWo', 'H', false, 'ipHrX!R');
        Cell('n', 'XWU', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XWU', 'H', false, 'ipHrX!R');
        Cell('n', 'XWX', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XWW', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XWS', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XWq', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XSo', '', true, 'ipH+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'XSo', 'H', false, 'ipHrX!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'XSU', '', true, 'ipH+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'XSU', 'H', false, 'ipHrX!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'XSX', '', true, 'ipH+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'XSW', '', true, 'ipH+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'XSS', '', true, 'ipH+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_3()
    begin
        Cell('n', 'Xqo', '', true, 'ipH+rX-H+q+H+oip+nip+.');
        Cell('n', 'Xqo', 'H', false, 'ipHrXHqH!B');
        Cell('n', 'XqU', '', true, 'ipH+rX-H+q+H+U+nip+.');
        Cell('n', 'XqU', 'H', false, 'ipHrXHqH!B');
        Cell('n', 'XqX', '', true, 'ipH+rX-H+q+!Rip+');
        Cell('n', 'XqW', '', true, 'ipH+rX-H+q+!Rip+');
        Cell('n', 'XqS', '', true, 'ipH+rX-H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Xqq', '', true, 'ipH+rX-H+q+H+q+nip+.');
        Cell('n', 'Xoo', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'Xoo', 'H', false, 'ipHrX!R');
        Cell('n', 'XoU', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XoU', 'H', false, 'ipHrX!R');
        Cell('n', 'XoX', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XoW', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XoS', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'Xoq', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XUo', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XUo', 'H', false, 'ipHrX!R');
        Cell('n', 'XUU', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XUU', 'H', false, 'ipHrX!R');
        Cell('n', 'XUX', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XUW', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XUS', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'XUq', '', true, 'ipH+rX-!Rip+');
        Cell('n', 'WXo', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WXo', 'H', false, 'ipHrW!R');
        Cell('n', 'WXU', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WXU', 'H', false, 'ipHrW!R');
        Cell('n', 'WXX', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WXW', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WXS', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WXq', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WWo', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WWo', 'H', false, 'ipHrW!R');
        Cell('n', 'WWU', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WWU', 'H', false, 'ipHrW!R');
        Cell('n', 'WWX', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WWW', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WWS', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WWq', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WSo', '', true, 'ipH+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'WSo', 'H', false, 'ipHrW!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'WSU', '', true, 'ipH+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'WSU', 'H', false, 'ipHrW!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'WSX', '', true, 'ipH+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'WSW', '', true, 'ipH+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'WSS', '', true, 'ipH+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'WSq', '', true, 'ipH+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Wqo', '', true, 'ipH+rW-H+q+H+oip+nip+.');
        Cell('n', 'Wqo', 'H', false, 'ipHrWHqH!B');
        Cell('n', 'WqU', '', true, 'ipH+rW-H+q+H+U+nip+.');
        Cell('n', 'WqU', 'H', false, 'ipHrWHqH!B');
        Cell('n', 'WqX', '', true, 'ipH+rW-H+q+!Rip+');
        Cell('n', 'WqW', '', true, 'ipH+rW-H+q+!Rip+');
        Cell('n', 'WqS', '', true, 'ipH+rW-H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Wqq', '', true, 'ipH+rW-H+q+H+q+nip+.');
        Cell('n', 'Woo', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'Woo', 'H', false, 'ipHrW!R');
        Cell('n', 'WoU', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WoU', 'H', false, 'ipHrW!R');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_4()
    begin
        Cell('n', 'WoX', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WoW', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WoS', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'Woq', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WUo', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WUo', 'H', false, 'ipHrW!R');
        Cell('n', 'WUU', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WUU', 'H', false, 'ipHrW!R');
        Cell('n', 'WUX', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WUW', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WUS', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'WUq', '', true, 'ipH+rW-!Rip+');
        Cell('n', 'SXo', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SXo', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SXU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SXU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SXX', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SXW', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SXS', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SXq', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SWo', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SWo', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SWU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SWU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SWX', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SWW', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SWS', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SWq', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SSo', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SSo', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SSU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SSU', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SSX', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SSW', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SSS', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'SSq', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Sqo', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Sqo', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'SqU', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_5()
    begin
        Cell('n', 'qXo', '', true, 'ipH+H+q+rX-!Rip+');
        Cell('n', 'qXo', 'H', false, 'ipHHqrX!R');
        Cell('n', 'qXU', '', true, 'ipH+H+q+rX-!Rip+');
        Cell('n', 'qXU', 'H', false, 'ipHHqrX!R');
        Cell('n', 'qXX', '', true, 'ipH+H+q+rX-!Rip+');
        Cell('n', 'qXW', '', true, 'ipH+H+q+rX-!Rip+');
        Cell('n', 'qXS', '', true, 'ipH+H+q+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qXq', '', true, 'ipH+H+q+rX-H+q+nip+.');
        Cell('n', 'qWo', '', true, 'ipH+H+q+rW-!Rip+');
        Cell('n', 'qWo', 'H', false, 'ipHHqrW!R');
        Cell('n', 'qWU', '', true, 'ipH+H+q+rW-!Rip+');
        Cell('n', 'qWU', 'H', false, 'ipHHqrW!R');
        Cell('n', 'qWX', '', true, 'ipH+H+q+rW-!Rip+');
        Cell('n', 'qWW', '', true, 'ipH+H+q+rW-!Rip+');
        Cell('n', 'qWS', '', true, 'ipH+H+q+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qWq', '', true, 'ipH+H+q+rW-H+q+nip+.');
        Cell('n', 'qSo', '', true, 'ipH+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qSo', 'H', false, 'ipHHq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'qSU', '', true, 'ipH+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qSU', 'H', false, 'ipHHq!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'qSX', '', true, 'ipH+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qSW', '', true, 'ipH+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qSS', '', true, 'ipH+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qSq', '', true, 'ipH+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qqo', '', true, 'ipH+H+q+H+q+H+oip+nip+.');
        Cell('n', 'qqo', 'H', false, 'ipHHqHqH!B');
        Cell('n', 'qqU', '', true, 'ipH+H+q+H+q+H+U+nip+.');
        Cell('n', 'qqU', 'H', false, 'ipHHqHqH!B');
        Cell('n', 'qqX', '', true, 'ipH+H+q+H+q+rX-nip+.');
        Cell('n', 'qqW', '', true, 'ipH+H+q+H+q+rW-nip+.');
        Cell('n', 'qqS', '', true, 'ipH+H+q+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qqq', '', true, 'ipH+H+q+H+q+H+q+nip+.');
        Cell('n', 'qoo', '', true, 'ipH+H+q+H+oip+H+oip+nip+.');
        Cell('n', 'qoo', 'H', false, 'ipHHqHoipH!B');
        Cell('n', 'qoU', '', true, 'ipH+H+q+H+oip+H+U+nip+.');
        Cell('n', 'qoU', 'H', false, 'ipHHqHoipH!B');
        Cell('n', 'qoX', '', true, 'ipH+H+q+H+oip+rX-nip+.');
        Cell('n', 'qoW', '', true, 'ipH+H+q+H+oip+rW-nip+.');
        Cell('n', 'qoS', '', true, 'ipH+H+q+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qoq', '', true, 'ipH+H+q+H+oip+H+q+nip+.');
        Cell('n', 'qUo', '', true, 'ipH+H+q+H+U+H+oip+nip+.');
        Cell('n', 'qUo', 'H', false, 'ipHHqHUH!B');
        Cell('n', 'qUU', '', true, 'ipH+H+q+H+U+H+U+nip+.');
        Cell('n', 'qUU', 'H', false, 'ipHHqHUH!B');
        Cell('n', 'qUX', '', true, 'ipH+H+q+H+U+rX-nip+.');
        Cell('n', 'qUW', '', true, 'ipH+H+q+H+U+rW-nip+.');
        Cell('n', 'qUS', '', true, 'ipH+H+q+H+U+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'qUq', '', true, 'ipH+H+q+H+U+H+q+nip+.');
        Cell('n', 'oXo', '', true, 'ipH+H+oip+rX-!Rip+');
        Cell('n', 'oXo', 'H', false, 'ipHHoiprX!R');
        Cell('n', 'oXU', '', true, 'ipH+H+oip+rX-!Rip+');
        Cell('n', 'oXU', 'H', false, 'ipHHoiprX!R');
        Cell('n', 'oXX', '', true, 'ipH+H+oip+rX-!Rip+');
        Cell('n', 'oXW', '', true, 'ipH+H+oip+rX-!Rip+');
        Cell('n', 'oXS', '', true, 'ipH+H+oip+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oXq', '', true, 'ipH+H+oip+rX-H+q+nip+.');
        Cell('n', 'oWo', '', true, 'ipH+H+oip+rW-!Rip+');
        Cell('n', 'oWo', 'H', false, 'ipHHoiprW!R');
        Cell('n', 'oWU', '', true, 'ipH+H+oip+rW-!Rip+');
        Cell('n', 'oWU', 'H', false, 'ipHHoiprW!R');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_6()
    begin
        Cell('n', 'oWX', '', true, 'ipH+H+oip+rW-!Rip+');
        Cell('n', 'oWW', '', true, 'ipH+H+oip+rW-!Rip+');
        Cell('n', 'oWS', '', true, 'ipH+H+oip+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oWq', '', true, 'ipH+H+oip+rW-H+q+nip+.');
        Cell('n', 'oSo', '', true, 'ipH+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oSo', 'H', false, 'ipHHoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'oSU', '', true, 'ipH+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oSU', 'H', false, 'ipHHoip!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'oSX', '', true, 'ipH+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oSW', '', true, 'ipH+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oSS', '', true, 'ipH+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oSq', '', true, 'ipH+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oqo', '', true, 'ipH+H+oip+H+q+H+oip+nip+.');
        Cell('n', 'oqo', 'H', false, 'ipHHoipHqH!B');
        Cell('n', 'oqU', '', true, 'ipH+H+oip+H+q+H+U+nip+.');
        Cell('n', 'oqU', 'H', false, 'ipHHoipHqH!B');
        Cell('n', 'oqX', '', true, 'ipH+H+oip+H+q+rX-nip+.');
        Cell('n', 'oqW', '', true, 'ipH+H+oip+H+q+rW-nip+.');
        Cell('n', 'oqS', '', true, 'ipH+H+oip+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oqq', '', true, 'ipH+H+oip+H+q+H+q+nip+.');
        Cell('n', 'ooo', '', true, 'ipH+H+oip+H+oip+H+oip+nip+.');
        Cell('n', 'ooo', 'H', false, 'ipHHoipHoipH!B');
        Cell('n', 'ooU', '', true, 'ipH+H+oip+H+oip+H+U+nip+.');
        Cell('n', 'ooU', 'H', false, 'ipHHoipHoipH!B');
        Cell('n', 'ooX', '', true, 'ipH+H+oip+H+oip+rX-nip+.');
        Cell('n', 'ooW', '', true, 'ipH+H+oip+H+oip+rW-nip+.');
        Cell('n', 'ooS', '', true, 'ipH+H+oip+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'ooq', '', true, 'ipH+H+oip+H+oip+H+q+nip+.');
        Cell('n', 'oUo', '', true, 'ipH+H+oip+H+U+H+oip+nip+.');
        Cell('n', 'oUo', 'H', false, 'ipHHoipHUH!B');
        Cell('n', 'oUU', '', true, 'ipH+H+oip+H+U+H+U+nip+.');
        Cell('n', 'oUU', 'H', false, 'ipHHoipHUH!B');
        Cell('n', 'oUX', '', true, 'ipH+H+oip+H+U+rX-nip+.');
        Cell('n', 'oUW', '', true, 'ipH+H+oip+H+U+rW-nip+.');
        Cell('n', 'oUS', '', true, 'ipH+H+oip+H+U+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'oUq', '', true, 'ipH+H+oip+H+U+H+q+nip+.');
        Cell('n', 'UXo', '', true, 'ipH+H+U+rX-!Rip+');
        Cell('n', 'UXo', 'H', false, 'ipHHUrX!R');
        Cell('n', 'UXU', '', true, 'ipH+H+U+rX-!Rip+');
        Cell('n', 'UXU', 'H', false, 'ipHHUrX!R');
        Cell('n', 'UXX', '', true, 'ipH+H+U+rX-!Rip+');
        Cell('n', 'UXW', '', true, 'ipH+H+U+rX-!Rip+');
        Cell('n', 'UXS', '', true, 'ipH+H+U+rX-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'UXq', '', true, 'ipH+H+U+rX-H+q+nip+.');
        Cell('n', 'UWo', '', true, 'ipH+H+U+rW-!Rip+');
        Cell('n', 'UWo', 'H', false, 'ipHHUrW!R');
        Cell('n', 'UWU', '', true, 'ipH+H+U+rW-!Rip+');
        Cell('n', 'UWU', 'H', false, 'ipHHUrW!R');
        Cell('n', 'UWX', '', true, 'ipH+H+U+rW-!Rip+');
        Cell('n', 'UWW', '', true, 'ipH+H+U+rW-!Rip+');
        Cell('n', 'UWS', '', true, 'ipH+H+U+rW-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'UWq', '', true, 'ipH+H+U+rW-H+q+nip+.');
        Cell('n', 'USo', '', true, 'ipH+H+U+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'USo', 'H', false, 'ipHHU!Report 95011 is a processing-only report. Output cannot be r');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_7()
    begin
        Cell('n', 'Uqo', '', true, 'ipH+H+U+H+q+H+oip+nip+.');
        Cell('n', 'Uqo', 'H', false, 'ipHHUHqH!B');
        Cell('n', 'UqU', '', true, 'ipH+H+U+H+q+H+U+nip+.');
        Cell('n', 'UqU', 'H', false, 'ipHHUHqH!B');
        Cell('n', 'UqX', '', true, 'ipH+H+U+H+q+rX-nip+.');
        Cell('n', 'UqW', '', true, 'ipH+H+U+H+q+rW-nip+.');
        Cell('n', 'UqS', '', true, 'ipH+H+U+H+q+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Uqq', '', true, 'ipH+H+U+H+q+H+q+nip+.');
        Cell('n', 'Uoo', '', true, 'ipH+H+U+H+oip+H+oip+nip+.');
        Cell('n', 'Uoo', 'H', false, 'ipHHUHoipH!B');
        Cell('n', 'UoU', '', true, 'ipH+H+U+H+oip+H+U+nip+.');
        Cell('n', 'UoU', 'H', false, 'ipHHUHoipH!B');
        Cell('n', 'UoX', '', true, 'ipH+H+U+H+oip+rX-nip+.');
        Cell('n', 'UoW', '', true, 'ipH+H+U+H+oip+rW-nip+.');
        Cell('n', 'UoS', '', true, 'ipH+H+U+H+oip+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'Uoq', '', true, 'ipH+H+U+H+oip+H+q+nip+.');
        Cell('n', 'UUo', '', true, 'ipH+H+U+H+U+H+oip+nip+.');
        Cell('n', 'UUo', 'H', false, 'ipHHUHUH!B');
        Cell('n', 'UUU', '', true, 'ipH+H+U+H+U+H+U+nip+.');
        Cell('n', 'UUU', 'H', false, 'ipHHUHUH!B');
        Cell('n', 'UUX', '', true, 'ipH+H+U+H+U+rX-nip+.');
        Cell('n', 'UUW', '', true, 'ipH+H+U+H+U+rW-nip+.');
        Cell('n', 'UUS', '', true, 'ipH+H+U+H+U+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'UUq', '', true, 'ipH+H+U+H+U+H+q+nip+.');
        Cell('n', 'X1o', '', true, 'ipH+rX-1+H+oip+nip+.');
        Cell('n', 'X1o', 'H', false, 'ipHrX1H!B');
        Cell('n', 'X1U', '', true, 'ipH+rX-1+H+U+nip+.');
        Cell('n', 'X1U', 'H', false, 'ipHrX1H!B');
        Cell('n', 'X1X', '', true, 'ipH+rX-1+!Rip+');
        Cell('n', 'X1W', '', true, 'ipH+rX-1+!Rip+');
        Cell('n', 'X1S', '', true, 'ipH+rX-1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'X1q', '', true, 'ipH+rX-1+H+q+nip+.');
        Cell('n', 'X0o', '', true, 'ipH+rX-0-!Rip+');
        Cell('n', 'X0o', 'H', false, 'ipHrX0!R');
        Cell('n', 'X0U', '', true, 'ipH+rX-0-!Rip+');
        Cell('n', 'X0U', 'H', false, 'ipHrX0!R');
        Cell('n', 'X0X', '', true, 'ipH+rX-0-!Rip+');
        Cell('n', 'X0W', '', true, 'ipH+rX-0-!Rip+');
        Cell('n', 'X0S', '', true, 'ipH+rX-0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'X0q', '', true, 'ipH+rX-0-H+q+nip+.');
        Cell('n', 'W1o', '', true, 'ipH+rW-1+H+oip+nip+.');
        Cell('n', 'W1o', 'H', false, 'ipHrW1H!B');
        Cell('n', 'W1U', '', true, 'ipH+rW-1+H+U+nip+.');
        Cell('n', 'W1U', 'H', false, 'ipHrW1H!B');
        Cell('n', 'W1X', '', true, 'ipH+rW-1+!Rip+');
        Cell('n', 'W1W', '', true, 'ipH+rW-1+!Rip+');
        Cell('n', 'W1S', '', true, 'ipH+rW-1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'W1q', '', true, 'ipH+rW-1+H+q+nip+.');
        Cell('n', 'W0o', '', true, 'ipH+rW-0-!Rip+');
        Cell('n', 'W0o', 'H', false, 'ipHrW0!R');
        Cell('n', 'W0U', '', true, 'ipH+rW-0-!Rip+');
        Cell('n', 'W0U', 'H', false, 'ipHrW0!R');
        Cell('n', 'W0X', '', true, 'ipH+rW-0-!Rip+');
        Cell('n', 'W0W', '', true, 'ipH+rW-0-!Rip+');
        Cell('n', 'W0S', '', true, 'ipH+rW-0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'W0q', '', true, 'ipH+rW-0-H+q+nip+.');
        Cell('n', 'S1o', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S1o', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'S1U', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S1U', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Check();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Handed3_n_8()
    begin
        Cell('n', 'S1X', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S1W', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S1S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S1q', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S0o', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S0o', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'S0U', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S0U', 'H', false, 'ipH!Report 95011 is a processing-only report. Output cannot be r');
        Cell('n', 'S0X', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S0W', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S0S', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'S0q', '', true, 'ipH+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'q1o', '', true, 'ipH+H+q+1+H+oip+nip+.');
        Cell('n', 'q1o', 'H', false, 'ipHHq1H!B');
        Cell('n', 'q1U', '', true, 'ipH+H+q+1+H+U+nip+.');
        Cell('n', 'q1U', 'H', false, 'ipHHq1H!B');
        Cell('n', 'q1X', '', true, 'ipH+H+q+1+rX-nip+.');
        Cell('n', 'q1W', '', true, 'ipH+H+q+1+rW-nip+.');
        Cell('n', 'q1S', '', true, 'ipH+H+q+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'q1q', '', true, 'ipH+H+q+1+H+q+nip+.');
        Cell('n', 'q0o', '', true, 'ipH+H+q+0-roip+nip+.');
        Cell('n', 'q0o', 'H', false, 'ipHHq0ron.');
        Cell('n', 'q0U', '', true, 'ipH+H+q+0-rU-nip+.');
        Cell('n', 'q0U', 'H', false, 'ipHHq0rUn.');
        Cell('n', 'q0X', '', true, 'ipH+H+q+0-rX-nip+.');
        Cell('n', 'q0W', '', true, 'ipH+H+q+0-rW-nip+.');
        Cell('n', 'q0S', '', true, 'ipH+H+q+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'q0q', '', true, 'ipH+H+q+0-H+q+nip+.');
        Cell('n', 'o1o', '', true, 'ipH+H+oip+1+H+oip+nip+.');
        Cell('n', 'o1o', 'H', false, 'ipHHoip1H!B');
        Cell('n', 'o1U', '', true, 'ipH+H+oip+1+H+U+nip+.');
        Cell('n', 'o1U', 'H', false, 'ipHHoip1H!B');
        Cell('n', 'o1X', '', true, 'ipH+H+oip+1+rX-nip+.');
        Cell('n', 'o1W', '', true, 'ipH+H+oip+1+rW-nip+.');
        Cell('n', 'o1S', '', true, 'ipH+H+oip+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'o1q', '', true, 'ipH+H+oip+1+H+q+nip+.');
        Cell('n', 'o0o', '', true, 'ipH+H+oip+0-roip+nip+.');
        Cell('n', 'o0o', 'H', false, 'ipHHoip0ron.');
        Cell('n', 'o0U', '', true, 'ipH+H+oip+0-rU-nip+.');
        Cell('n', 'o0U', 'H', false, 'ipHHoip0rUn.');
        Cell('n', 'o0X', '', true, 'ipH+H+oip+0-rX-nip+.');
        Cell('n', 'o0W', '', true, 'ipH+H+oip+0-rW-nip+.');
        Cell('n', 'o0S', '', true, 'ipH+H+oip+0-!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'o0q', '', true, 'ipH+H+oip+0-H+q+nip+.');
        Cell('n', 'U1o', '', true, 'ipH+H+U+1+H+oip+nip+.');
        Cell('n', 'U1o', 'H', false, 'ipHHU1H!B');
        Cell('n', 'U1U', '', true, 'ipH+H+U+1+H+U+nip+.');
        Cell('n', 'U1U', 'H', false, 'ipHHU1H!B');
        Cell('n', 'U1X', '', true, 'ipH+H+U+1+rX-nip+.');
        Cell('n', 'U1W', '', true, 'ipH+H+U+1+rW-nip+.');
        Cell('n', 'U1S', '', true, 'ipH+H+U+1+!Report 95011 is a processing-only report. Output cannot be rip+');
        Cell('n', 'U1q', '', true, 'ipH+H+U+1+H+q+nip+.');
        Cell('n', 'U0o', '', true, 'ipH+H+U+0-roip+nip+.');
        Cell('n', 'U0o', 'H', false, 'ipHHU0ron.');
        Cell('n', 'U0U', '', true, 'ipH+H+U+0-rU-nip+.');
        Cell('n', 'U0U', 'H', false, 'ipHHU0rUn.');
        Cell('n', 'U0X', '', true, 'ipH+H+U+0-rX-nip+.');
        Cell('n', 'U0W', '', true, 'ipH+H+U+0-rW-nip+.');
        Check();
    end;

    local procedure Cell(TestPlan: Text; HandlerPlan: Text; Arm: Text; Getter: Boolean; Expected: Text)
    var
        V: Report "RHS Proc";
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
                        'n': Report.RunModal(Report::"RHS Proc");
                        'f': Report.RunModal(Report::"RHS Proc", false, false);
                        't': Report.RunModal(Report::"RHS Proc", true, false);
                        'r': Report.Run(Report::"RHS Proc");
                        'g': Report.Run(Report::"RHS Proc", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Proc"));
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
        Report.RunModal(Report::"RHS Proc");
        Cells := Every.ToText();
        Failed := Bad;
        Every.Clear();
        Bad := false;
        if Failed then
            Error('%1', 'cells ' + Cells);
    end;

    [ReportHandler]
    procedure Handler(var Rep: Report "RHS Proc")
    var
        Mine: Report "RHS Proc";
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
                        'n': Report.RunModal(Report::"RHS Proc");
                        'f': Report.RunModal(Report::"RHS Proc", false, false);
                        't': Report.RunModal(Report::"RHS Proc", true, false);
                        'r': Report.Run(Report::"RHS Proc");
                        'g': Report.Run(Report::"RHS Proc", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Proc"));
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
                        'n': Report.RunModal(Report::"RHS Proc");
                        'f': Report.RunModal(Report::"RHS Proc", false, false);
                        't': Report.RunModal(Report::"RHS Proc", true, false);
                        'r': Report.Run(Report::"RHS Proc");
                        'g': Report.Run(Report::"RHS Proc", false, false);
                        'Q': Log.Add(Report.RunRequestPage(Report::"RHS Proc"));
                    end;
                    Log.Add(Step);
                    if Log.Getter() then
                        Log.Flag(Rep.UseRequestPage());
                end;
        end;
    end;

    var
        Log: Codeunit "RHS Log Proc";
        Every: TextBuilder;
        Bad: Boolean;
}
