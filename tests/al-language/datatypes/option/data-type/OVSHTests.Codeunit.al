// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84052, 84064, 84065, 84066, 84067 (OVSH *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): which text Evaluate reads in a subscriber that shows captions.
codeunit 84067 "OVSH Tests"
{
    Subtype = Test;

    var
        MP: Codeunit "OVSH MP";
        WP: Codeunit "OVSH WP";

    [Test]
    procedure Swapped()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVSH Row";
        T: Text;
        Seen: Text;
        R: Text;
    begin
        foreach T in '2,1,0,Third,Second,First,cap, Cap ,third'.Split(',') do begin
            Seen := '';
            Row.Swap := Row.Swap::Second;
            MP.Raise(Row.Swap, T, '', Seen);
            R += ' @@ MP [' + T + ']: ' + Seen + ' after=' + Format(Row.Swap, 0, 2);
            Seen := '';
            Row.Swap := Row.Swap::Second;
            WP.Raise(Row.Swap, T, '', Seen);
            R += ' @@ WP [' + T + ']: ' + Seen + ' after=' + Format(Row.Swap, 0, 2);
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ MP [2]: true 2 after=0 @@ WP [2]: true 2 after=0 @@ MP [1]: true Third after=1 @@ WP [1]: true Third after=1 @@ MP [0]: true 2 after=0 @@ WP [0]: true 2 after=0 @@ MP [Third]: true Third after=1 @@ WP [Third]: true Third after=1 @@ MP [Second]: true Third after=1 @@ WP [Second]: true Third after=1 @@ MP [First]: true 2 after=0 @@ WP [First]: true 2 after=0 @@ MP [cap]: true Cap after=2 @@ WP [cap]: true Cap after=2 @@ MP [ Cap ]: true Cap after=2 @@ WP [ Cap ]: true Cap after=2 @@ MP [third]: true Third after=1 @@ WP [third]: true Third after=1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVSH Row";
        T: Text;
        Seen: Text;
        R: Text;
    begin
        foreach T in 'three,THIRD, Two ,7,+1,-1,none,Thr'.Split(',') do begin
            Seen := '';
            Row.Opt := Row.Opt::Second;
            MP.Raise(Row.Opt, T, '', Seen);
            R += ' @@ MP [' + T + ']: ' + Seen + ' after=' + Format(Row.Opt, 0, 2);
            Seen := '';
            Row.Opt := Row.Opt::Second;
            WP.Raise(Row.Opt, T, '', Seen);
            R += ' @@ WP [' + T + ']: ' + Seen + ' after=' + Format(Row.Opt, 0, 2);
        end;
        Seen := '';
        MP.Raise(Row.Opt, '', '', Seen);
        R += ' @@ MP []: ' + Seen + ' after=' + Format(Row.Opt, 0, 2);
        Seen := '';
        WP.Raise(Row.Opt, '', '', Seen);
        R += ' @@ WP []: ' + Seen + ' after=' + Format(Row.Opt, 0, 2);
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ MP [three]: true Three after=2 @@ WP [three]: true Three after=2 @@ MP [THIRD]: true Three after=2 @@ WP [THIRD]: true Three after=2 @@ MP [ Two ]: true Two after=1 @@ WP [ Two ]: true Two after=1 @@ MP [7]: true 7 after=7 @@ WP [7]: true 7 after=7 @@ MP [+1]: true Two after=1 @@ WP [+1]: true Two after=1 @@ MP [-1]: false Two after=1 @@ WP [-1]: false Two after=1 @@ MP [none]: false Two after=1 @@ WP [none]: false Two after=1 @@ MP [Thr]: false Two after=1 @@ WP [Thr]: false Two after=1 @@ MP []: false Two after=1 @@ WP []: false Two after=1');
        Observer.Verify();
    end;

    [Test]
    procedure Statement()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVSH Row";
        T: Text;
        Seen: Text;
        R: Text;
    begin
        foreach T in 'Three,Third,none'.Split(',') do begin
            Seen := '';
            Row.Opt := Row.Opt::Second;
            if TryMP(Row, T, Seen) then;
            R += ' @@ MP [' + T + ']: ' + Seen + ' after=' + Format(Row.Opt, 0, 2) + ' err=' + GetLastErrorText();
            ClearLastError();
            Seen := '';
            Row.Opt := Row.Opt::Second;
            if TryWP(Row, T, Seen) then;
            R += ' @@ WP [' + T + ']: ' + Seen + ' after=' + Format(Row.Opt, 0, 2) + ' err=' + GetLastErrorText();
            ClearLastError();
        end;
        Observer.Observe('cells', R);
        Observer.Expect('cells', ' @@ MP [Three]: read Three after=2 err= @@ WP [Three]: read Three after=2 err= @@ MP [Third]: read Three after=2 err= @@ WP [Third]: read Three after=2 err= @@ MP [none]:  after=1 err=''none'' is not an option. The existing options are: One,Two,Three @@ WP [none]:  after=1 err=''none'' is not an option. The existing options are: One,Two,Three');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryMP(var Row: Record "OVSH Row"; T: Text; var Seen: Text)
    begin
        MP.Raise(Row.Opt, T, 'statement', Seen);
    end;

    [TryFunction]
    local procedure TryWP(var Row: Record "OVSH Row"; T: Text; var Seen: Text)
    begin
        WP.Raise(Row.Opt, T, 'statement', Seen);
    end;
}
