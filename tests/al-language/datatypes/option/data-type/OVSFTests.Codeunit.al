// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84051, 84056, 84057, 84058, 84059, 84060, 84061, 84062, 84063 (OVSF *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, more types, publishers and paths.
codeunit 84063 "OVSF Tests"
{
    Subtype = Test;

    var
        Pub: Codeunit "OVSF Pub";

    [Test]
    procedure Values()
    var
        Observer: Codeunit "Probe Observer";
        Ch: Char;
        By: Byte;
        Df: DateFormula;
        Ri: RecordId;
        Op: Option A,B,C;
        A: array[2] of Integer;
    begin
        asserterror Pub.Values(Ch, By, Df, Ri, Op, A);
        Observer.Observe('cells', ' @@ char: ' + Format(Ch, 0, 9) + ' @@ byte: ' + Format(By, 0, 9) + ' @@ dateformula: ' + Format(Df, 0, 9) + ' @@ recordid: ' + Format(Ri, 0, 9) + ' @@ option: ' + Format(Op) + ' @@ array: ' + Format(A[2], 0, 9));
        Observer.Expect('cells', ' @@ char: n @@ byte: \u0002 @@ dateformula: 2D @@ recordid: OVSF Row: 2 @@ option: C @@ array: 2');
        Observer.Verify();
    end;

    [Test]
    procedure Assigned()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "OVSF Row";
        J: JsonObject;
        L: List of [Integer];
        Dc: Dictionary of [Integer, Integer];
        Tb: TextBuilder;
        Rr: RecordRef;
        JT: Text;
    begin
        asserterror Pub.Assigned(R, J, L, Dc, Tb, Rr);
        J.WriteTo(JT);
        Observer.Observe('cells', ' @@ record assigned: ' + R.Txt + ' @@ json assigned: ' + JT + ' @@ list assigned: ' + Format(L.Count(), 0, 9) + ' @@ dictionary assigned: ' + Format(Dc.Count(), 0, 9) + ' @@ textbuilder assigned: ' + Tb.ToText() + ' @@ recordref open: ' + Format(Rr.Number(), 0, 9));
        Observer.Expect('cells', ' @@ record assigned: new @@ json assigned: {"new":1} @@ list assigned: 2 @@ dictionary assigned: 2 @@ textbuilder assigned: new @@ recordref open: 84051');
        Observer.Verify();
    end;

    [Test]
    procedure Instances()
    var
        Observer: Codeunit "Probe Observer";
        One: Codeunit "OVSF One";
        Cu: Codeunit "OVSF One";
        Sh: Interface "OVSF Shape";
        X: XmlDocument;
        XT: Text;
    begin
        Sh := One;
        XmlDocument.ReadFrom('<old/>', X);
        asserterror Pub.Instances(Sh, Cu, X);
        X.WriteTo(XT);
        Observer.Observe('cells', ' @@ interface: ' + Sh.Name() + ' @@ codeunit: ' + Format(Cu.GetHeld(), 0, 9) + ' @@ xml is new: ' + Format(XT.Contains('new'), 0, 9));
        Observer.Expect('cells', ' @@ interface: two @@ codeunit: 2 @@ xml is new: true');
        Observer.Verify();
    end;

    [Test]
    procedure Several()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Text;
        T: Text;
        I: Integer;
        Log: Text;
    begin
        foreach Mode in 'a,b,ab'.Split(',') do begin
            T := '';
            I := 0;
            asserterror Pub.Plain(Mode, T, I);
            Log += ' @@ several ' + Mode + ': ' + T + '/' + Format(I, 0, 9) + ' ' + GetLastErrorText();
        end;
        Observer.Observe('cells', Log);
        Observer.Expect('cells', ' @@ several a: a/1 boom a @@ several b: ab/2 boom b @@ several ab: a/1 boom a');
        Observer.Verify();
    end;

    [Test]
    procedure Isolated()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Text;
        T: Text;
        I: Integer;
        Log: Text;
    begin
        foreach Mode in 'a,b,ab'.Split(',') do begin
            T := '';
            I := 0;
            Pub.Isolated(Mode, T, I);
            Log += ' @@ isolated ' + Mode + ': ' + T + '/' + Format(I, 0, 9);
        end;
        Observer.Observe('cells', Log);
        Observer.Expect('cells', ' @@ isolated a: ab/2 @@ isolated b: ab/2 @@ isolated ab: ab/2');
        Observer.Verify();
    end;

    [Test]
    procedure Publishers()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "OVSF Row";
        P: Page "OVSF Page";
        M: Codeunit "OVSF Sub Manual";
        T: Text;
        I: Integer;
        Log: Text;
    begin
        asserterror Pub.Business('a', T, I);
        Log += ' @@ business: ' + T + '/' + Format(I, 0, 9);
        asserterror Pub.Internal('a', T, I);
        Log += ' @@ internal: ' + T + '/' + Format(I, 0, 9);
        asserterror R.OnTable('a', T, I);
        Log += ' @@ table: ' + T + '/' + Format(I, 0, 9);
        asserterror P.OnPage('a', T, I);
        Log += ' @@ page: ' + T + '/' + Format(I, 0, 9);
        BindSubscription(M);
        asserterror Pub.ManualOnly(T, I);
        Log += ' @@ manual: ' + T + '/' + Format(I, 0, 9);
        asserterror Pub.ByValue(T, I);
        Log += ' @@ by value: ' + T + '/' + Format(I, 0, 9);
        Observer.Observe('cells', Log);
        Observer.Expect('cells', ' @@ business: a/1 @@ internal: aa/2 @@ table: aaa/3 @@ page: aaaa/4 @@ manual: aaaam/5 @@ by value: aaaam/6');
        Observer.Verify();
    end;

    [Test]
    procedure Paths()
    var
        Observer: Codeunit "Probe Observer";
        Run: Codeunit "OVSF Runner";
        T: Text;
        I: Integer;
        Log: Text;
    begin
        asserterror Pub.Nested('procedure', T, I);
        Log += ' @@ nested procedure: ' + T + '/' + Format(I, 0, 9);
        T := '';
        I := 0;
        asserterror Pub.Nested('event', T, I);
        Log += ' @@ nested event: ' + T + '/' + Format(I, 0, 9);
        T := '';
        I := 0;
        asserterror HandOn(T, I);
        Log += ' @@ caller hands on: ' + T + '/' + Format(I, 0, 9);
        T := '';
        I := 0;
        asserterror HandByValue(T, I);
        Log += ' @@ caller by value: ' + T + '/' + Format(I, 0, 9);
        Commit();
        if Run.Run() then;
        Log += ' @@ codeunit run: ' + Run.Shown();
        Observer.Observe('cells', Log);
        Observer.Expect('cells', ' @@ nested procedure: np/101 @@ nested event: na/101 @@ caller hands on: a/1 @@ caller by value: /1 @@ codeunit run: a/1');
        Observer.Verify();
    end;

    [Test]
    procedure TableTriggers()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "OVSF Row";
        Log: Text;
    begin
        asserterror R.Insert();
        Log += ' @@ insert: ' + R.Txt;
        R.Txt := '';
        asserterror R.Validate(Num, 5);
        Log += ' @@ validate: ' + R.Txt + '/' + Format(R.Num, 0, 9);
        Observer.Observe('cells', Log);
        Observer.Expect('cells', ' @@ insert: new @@ validate: /0');
        Observer.Verify();
    end;

    local procedure HandOn(var T: Text; var I: Integer)
    begin
        Pub.Plain('a', T, I);
    end;

    local procedure HandByValue(T: Text; var I: Integer)
    begin
        Pub.Plain('a', T, I);
    end;
}
