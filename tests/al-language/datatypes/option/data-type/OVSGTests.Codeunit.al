// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84051, 84052 (OVSG *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): Evaluate and by value in a subscriber that shows the captions of the handed field.
codeunit 84052 "OVSG Tests"
{
    Subtype = Test;

    var
        MP: Codeunit "OVSG MP";
        WP: Codeunit "OVSG WP";

    [Test]
    procedure CaptionField_MP()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVSG Row";
        Cmd: Text;
        Seen: Text;
        R: Text;
    begin
        foreach Cmd in Cmds() do begin
            Seen := '';
            Row.OptCap := Row.OptCap::Second;
            MP.Raise(Row.OptCap, Cmd, Seen);
            R += ' @@ ' + Cmd + ': ' + Seen + ' after=' + Format(Row.OptCap, 0, 2);
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ eval caption: true 2 after=2 @@ eval name: true 2 after=2 @@ eval number: true 2 after=2 @@ here: true 2 after=2 @@ here name: true 2 after=2 @@ by value: 1/1 after=1 @@ by value here: 1/1 after=1 @@ by value members: Second/1 after=1 @@ by value eval caption: false 1 after=1 @@ by value eval name: false 1 after=1 @@ local members: Second/1 after=1 @@ variant: Two after=1 @@ strsubstno: Two after=1');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionField_WP()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVSG Row";
        Cmd: Text;
        Seen: Text;
        R: Text;
    begin
        foreach Cmd in Cmds() do begin
            Seen := '';
            Row.OptCap := Row.OptCap::Second;
            WP.Raise(Row.OptCap, Cmd, Seen);
            R += ' @@ ' + Cmd + ': ' + Seen + ' after=' + Format(Row.OptCap, 0, 2);
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ eval caption: true 2 after=2 @@ eval name: true 2 after=2 @@ eval number: true 2 after=2 @@ here: true 2 after=2 @@ here name: true 2 after=2 @@ by value: 1/1 after=1 @@ by value here: 1/1 after=1 @@ by value members: Second/1 after=1 @@ by value eval caption: false 1 after=1 @@ by value eval name: false 1 after=1 @@ local members: Second/1 after=1 @@ variant: Two after=1 @@ strsubstno: Two after=1');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionFieldViaVar_MP()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVSG Row";
        Cmd: Text;
        Seen: Text;
        R: Text;
    begin
        foreach Cmd in Cmds() do begin
            Seen := '';
            Row.OptCap := Row.OptCap::Second;
            ViaMP(Row.OptCap, Cmd, Seen);
            R += ' @@ ' + Cmd + ': ' + Seen + ' after=' + Format(Row.OptCap, 0, 2);
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ eval caption: true 2 after=2 @@ eval name: true 2 after=2 @@ eval number: true 2 after=2 @@ here: true 2 after=2 @@ here name: true 2 after=2 @@ by value: 1/1 after=1 @@ by value here: 1/1 after=1 @@ by value members: Second/1 after=1 @@ by value eval caption: false 1 after=1 @@ by value eval name: false 1 after=1 @@ local members: Second/1 after=1 @@ variant: Two after=1 @@ strsubstno: Two after=1');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionFieldViaVar_WP()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVSG Row";
        Cmd: Text;
        Seen: Text;
        R: Text;
    begin
        foreach Cmd in Cmds() do begin
            Seen := '';
            Row.OptCap := Row.OptCap::Second;
            ViaWP(Row.OptCap, Cmd, Seen);
            R += ' @@ ' + Cmd + ': ' + Seen + ' after=' + Format(Row.OptCap, 0, 2);
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ eval caption: true 2 after=2 @@ eval name: true 2 after=2 @@ eval number: true 2 after=2 @@ here: true 2 after=2 @@ here name: true 2 after=2 @@ by value: 1/1 after=1 @@ by value here: 1/1 after=1 @@ by value members: Second/1 after=1 @@ by value eval caption: false 1 after=1 @@ by value eval name: false 1 after=1 @@ local members: Second/1 after=1 @@ variant: Two after=1 @@ strsubstno: Two after=1');
        Observer.Verify();
    end;

    [Test]
    procedure Local_MP()
    var
        Observer: Codeunit "Probe Observer";
        L: Option First,Second,Third;
        Cmd: Text;
        Seen: Text;
        R: Text;
    begin
        foreach Cmd in Cmds() do begin
            Seen := '';
            L := L::Second;
            MP.Raise(L, Cmd, Seen);
            R += ' @@ ' + Cmd + ': ' + Seen + ' after=' + Format(L, 0, 2);
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ eval caption: false 1 after=1 @@ eval name: true 2 after=2 @@ eval number: true 2 after=2 @@ here: false 1 after=1 @@ here name: true 2 after=2 @@ by value: 1/1 after=1 @@ by value here: 1/1 after=1 @@ by value members: Second/1 after=1 @@ by value eval caption: false 1 after=1 @@ by value eval name: false 1 after=1 @@ local members: Second/1 after=1 @@ variant: Second after=1 @@ strsubstno: Second after=1');
        Observer.Verify();
    end;

    [Test]
    procedure Local_WP()
    var
        Observer: Codeunit "Probe Observer";
        L: Option First,Second,Third;
        Cmd: Text;
        Seen: Text;
        R: Text;
    begin
        foreach Cmd in Cmds() do begin
            Seen := '';
            L := L::Second;
            WP.Raise(L, Cmd, Seen);
            R += ' @@ ' + Cmd + ': ' + Seen + ' after=' + Format(L, 0, 2);
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ eval caption: false 1 after=1 @@ eval name: true 2 after=2 @@ eval number: true 2 after=2 @@ here: false 1 after=1 @@ here name: true 2 after=2 @@ by value: 1/1 after=1 @@ by value here: 1/1 after=1 @@ by value members: Second/1 after=1 @@ by value eval caption: false 1 after=1 @@ by value eval name: false 1 after=1 @@ local members: Second/1 after=1 @@ variant: Second after=1 @@ strsubstno: Second after=1');
        Observer.Verify();
    end;

    local procedure ViaMP(var V: Option First,Second,Third; Cmd: Text; var Seen: Text)
    begin
        MP.Raise(V, Cmd, Seen);
    end;

    local procedure ViaWP(var V: Option First,Second,Third; Cmd: Text; var Seen: Text)
    begin
        WP.Raise(V, Cmd, Seen);
    end;

    local procedure Cmds() L: List of [Text]
    begin
        L.Add('eval caption');
        L.Add('eval name');
        L.Add('eval number');
        L.Add('here');
        L.Add('here name');
        L.Add('by value');
        L.Add('by value here');
        L.Add('by value members');
        L.Add('by value eval caption');
        L.Add('by value eval name');
        L.Add('local members');
        L.Add('variant');
        L.Add('strsubstno');
    end;
}
