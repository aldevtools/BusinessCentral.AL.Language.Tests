// Scope: in-scope
// Evaluate into an enum, under GlobalLanguage 1033 and 1031, with a number (bare or signed), a value name in both cases
//   and, for extended enums, the ordinal an enum extension adds. 24 enums: which of the app's translation files hold a
//   unit for the first value (or for the extension's value) crossed with where the second or the added value comes from.
//   All texts answer true under every one of these file states.
// The statement form is measured where an en-US unit replaces the source caption and the text is that source caption
//   ("TLNU Enu Choice" of TlCaptionWithoutUnit.al, "TLCF B Choice" of TlCaptionInForce.al): it fails.
// Each entry of an observation is text=<Evaluate result><ordinal held afterwards>.
// local object: the 24 enums and 16 enum extensions; each needs its own translation units, and no shared enum has them.
// Fixtures used: Probe Observer (codeunit 69160); enums 54141 to 54148 of AL Language XApp C.
// Values: measured on a local BC 28 series, minor 5, with standalone apps of the same shapes; not pinned by a CI run on
//   this pull request.

enum 60255 "TLCF Ev EnD"
{
    value(0; Ma) { Caption = 'TLCF ev EnD'; }
    value(1; Mb) { Caption = 'TLCF ev other EnD'; }
}

enum 60256 "TLCF Ev EnE"
{
    value(0; Ma) { Caption = 'TLCF ev EnE'; }
    value(1; Mb) { Caption = 'TLCF ev other EnE'; }
}

enum 60257 "TLCF Ev EnB"
{
    value(0; Ma) { Caption = 'TLCF ev EnB'; }
    value(1; Mb) { Caption = 'TLCF ev other EnB'; }
}

enum 60258 "TLCF Ev EnN"
{
    value(0; Ma) { Caption = 'TLCF ev EnN'; }
    value(1; Mb) { Caption = 'TLCF ev other EnN'; }
}

enum 60259 "TLCF Ev EoD"
{
    value(0; Ma) { Caption = 'TLCF ev EoD'; }
    value(1; Mb) { Caption = 'TLCF ev other EoD'; }
}

enum 60260 "TLCF Ev EoE"
{
    value(0; Ma) { Caption = 'TLCF ev EoE'; }
    value(1; Mb) { Caption = 'TLCF ev other EoE'; }
}

enum 60261 "TLCF Ev EoB"
{
    value(0; Ma) { Caption = 'TLCF ev EoB'; }
    value(1; Mb) { Caption = 'TLCF ev other EoB'; }
}

enum 60262 "TLCF Ev EoN"
{
    value(0; Ma) { Caption = 'TLCF ev EoN'; }
    value(1; Mb) { Caption = 'TLCF ev other EoN'; }
}

enum 60263 "TLCF Ev EyD"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EyD'; }
    value(1; Mb) { Caption = 'TLCF ev other EyD'; }
}

enumextension 60252 "TLCF Ev EyD Ext" extends "TLCF Ev EyD"
{
    value(60; Mx) { Caption = 'TLCF ev ext EyD'; }
}

enum 60264 "TLCF Ev EyE"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EyE'; }
    value(1; Mb) { Caption = 'TLCF ev other EyE'; }
}

enumextension 60253 "TLCF Ev EyE Ext" extends "TLCF Ev EyE"
{
    value(60; Mx) { Caption = 'TLCF ev ext EyE'; }
}

enum 60265 "TLCF Ev EyB"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EyB'; }
    value(1; Mb) { Caption = 'TLCF ev other EyB'; }
}

enumextension 60254 "TLCF Ev EyB Ext" extends "TLCF Ev EyB"
{
    value(60; Mx) { Caption = 'TLCF ev ext EyB'; }
}

enum 60266 "TLCF Ev EyN"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EyN'; }
    value(1; Mb) { Caption = 'TLCF ev other EyN'; }
}

enumextension 60255 "TLCF Ev EyN Ext" extends "TLCF Ev EyN"
{
    value(60; Mx) { Caption = 'TLCF ev ext EyN'; }
}

enumextension 60256 "TLCF Ev ExD Ext" extends "TLCF Ev ExD"
{
    value(70; Mx) { Caption = 'TLCF ev ext ExD'; }
}

enumextension 60257 "TLCF Ev ExE Ext" extends "TLCF Ev ExE"
{
    value(70; Mx) { Caption = 'TLCF ev ext ExE'; }
}

enumextension 60258 "TLCF Ev ExB Ext" extends "TLCF Ev ExB"
{
    value(70; Mx) { Caption = 'TLCF ev ext ExB'; }
}

enumextension 60259 "TLCF Ev ExN Ext" extends "TLCF Ev ExN"
{
    value(70; Mx) { Caption = 'TLCF ev ext ExN'; }
}

enum 60267 "TLCF Ev EwD"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EwD'; }
}

enumextension 60260 "TLCF Ev EwD Ext" extends "TLCF Ev EwD"
{
    value(60; Mx) { Caption = 'TLCF ev ext EwD'; }
}

enum 60268 "TLCF Ev EwE"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EwE'; }
}

enumextension 60261 "TLCF Ev EwE Ext" extends "TLCF Ev EwE"
{
    value(60; Mx) { Caption = 'TLCF ev ext EwE'; }
}

enum 60269 "TLCF Ev EwB"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EwB'; }
}

enumextension 60262 "TLCF Ev EwB Ext" extends "TLCF Ev EwB"
{
    value(60; Mx) { Caption = 'TLCF ev ext EwB'; }
}

enum 60270 "TLCF Ev EwN"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF ev EwN'; }
}

enumextension 60263 "TLCF Ev EwN Ext" extends "TLCF Ev EwN"
{
    value(60; Mx) { Caption = 'TLCF ev ext EwN'; }
}

enumextension 60264 "TLCF Ev EzD Ext" extends "TLCF Ev EzD"
{
    value(70; Mx) { Caption = 'TLCF ev ext EzD'; }
}

enumextension 60265 "TLCF Ev EzE Ext" extends "TLCF Ev EzE"
{
    value(70; Mx) { Caption = 'TLCF ev ext EzE'; }
}

enumextension 60266 "TLCF Ev EzB Ext" extends "TLCF Ev EzB"
{
    value(70; Mx) { Caption = 'TLCF ev ext EzB'; }
}

enumextension 60267 "TLCF Ev EzN Ext" extends "TLCF Ev EzN"
{
    value(70; Mx) { Caption = 'TLCF ev ext EzN'; }
}

codeunit 60363 "TlCaption Evaluate"
{
    Subtype = Test;

    [Test]
    procedure Evaluate_SecondValueWithoutUnit_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EnD());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EnD());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EnD() Seen: Text
    var
        Choice: Enum "TLCF Ev EnD";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_SecondValueWithoutUnit_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EnE());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EnE());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EnE() Seen: Text
    var
        Choice: Enum "TLCF Ev EnE";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_SecondValueWithoutUnit_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EnB());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EnB());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EnB() Seen: Text
    var
        Choice: Enum "TLCF Ev EnB";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_SecondValueWithoutUnit_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EnN());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EnN());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EnN() Seen: Text
    var
        Choice: Enum "TLCF Ev EnN";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_SecondValueWithDeDeUnit_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EoD());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EoD());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EoD() Seen: Text
    var
        Choice: Enum "TLCF Ev EoD";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_SecondValueWithDeDeUnit_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EoE());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EoE());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EoE() Seen: Text
    var
        Choice: Enum "TLCF Ev EoE";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_SecondValueWithDeDeUnit_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EoB());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EoB());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EoB() Seen: Text
    var
        Choice: Enum "TLCF Ev EoB";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_SecondValueWithDeDeUnit_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EoN());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EoN());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0');
        Observer.Verify();
    end;

    local procedure Evaluate_EoN() Seen: Text
    var
        Choice: Enum "TLCF Ev EoN";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByItsOwnApp_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EyD());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EyD());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EyD() Seen: Text
    var
        Choice: Enum "TLCF Ev EyD";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByItsOwnApp_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EyE());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EyE());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EyE() Seen: Text
    var
        Choice: Enum "TLCF Ev EyE";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByItsOwnApp_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EyB());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EyB());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EyB() Seen: Text
    var
        Choice: Enum "TLCF Ev EyB";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByItsOwnApp_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EyN());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EyN());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EyN() Seen: Text
    var
        Choice: Enum "TLCF Ev EyN";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByAnotherApp_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_ExD());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_ExD());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_ExD() Seen: Text
    var
        Choice: Enum "TLCF Ev ExD";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByAnotherApp_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_ExE());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_ExE());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_ExE() Seen: Text
    var
        Choice: Enum "TLCF Ev ExE";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByAnotherApp_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_ExB());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_ExB());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_ExB() Seen: Text
    var
        Choice: Enum "TLCF Ev ExB";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_ExtendedByAnotherApp_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_ExN());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_ExN());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_ExN() Seen: Text
    var
        Choice: Enum "TLCF Ev ExN";
        Ok: Boolean;
    begin
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnOwnExtensionValue_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EwD());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EwD());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EwD() Seen: Text
    var
        Choice: Enum "TLCF Ev EwD";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnOwnExtensionValue_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EwE());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EwE());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EwE() Seen: Text
    var
        Choice: Enum "TLCF Ev EwE";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnOwnExtensionValue_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EwB());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EwB());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EwB() Seen: Text
    var
        Choice: Enum "TLCF Ev EwB";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnOwnExtensionValue_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EwN());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EwN());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;60=true60;+60=true60');
        Observer.Verify();
    end;

    local procedure Evaluate_EwN() Seen: Text
    var
        Choice: Enum "TLCF Ev EwN";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '60');
        Seen += ';60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+60');
        Seen += ';+60=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnForeignExtensionValue_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EzD());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EzD());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_EzD() Seen: Text
    var
        Choice: Enum "TLCF Ev EzD";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnForeignExtensionValue_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EzE());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EzE());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_EzE() Seen: Text
    var
        Choice: Enum "TLCF Ev EzE";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnForeignExtensionValue_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EzB());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EzB());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_EzB() Seen: Text
    var
        Choice: Enum "TLCF Ev EzB";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure Evaluate_UnitOnForeignExtensionValue_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en_us', Evaluate_EzN());
        GlobalLanguage(1031);
        Observer.Observe('de_de', Evaluate_EzN());
        GlobalLanguage(Saved);
        Observer.Expect('en_us', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Expect('de_de', ';11=true11;+5=true5;+1=true1;1=true1;Ma=true0;ma=true0;70=true70;+70=true70');
        Observer.Verify();
    end;

    local procedure Evaluate_EzN() Seen: Text
    var
        Choice: Enum "TLCF Ev EzN";
        Ok: Boolean;
    begin
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '11');
        Seen += ';11=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+5');
        Seen += ';+5=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+1');
        Seen += ';+1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '1');
        Seen += ';1=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Ma');
        Seen += ';Ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'ma');
        Seen += ';ma=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '70');
        Seen += ';70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, '+70');
        Seen += ';+70=' + Format(Ok, 0, 9) + Format(Choice.AsInteger(), 0, 9);
    end;

    [Test]
    procedure EvaluateStatement_SourceCaption_EnUsUnitOnly_1033()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLNU Enu Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Choice := Choice::Two;
        asserterror Evaluate(Choice, 'TLNU enu value');
        GlobalLanguage(Saved);
        Observer.Observe('value', Format(Choice.AsInteger(), 0, 9));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
        Observer.Expect('value', '1');
        Observer.Expect('code', 'InvalidOptionString');
        Observer.Expect('text', '''TLNU enu value'' is not an option. The existing options are: TLNU enu value US,TLNU enu other');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateStatement_SourceCaption_EnUsUnitOnly_1031()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLNU Enu Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Two;
        asserterror Evaluate(Choice, 'TLNU enu value');
        GlobalLanguage(Saved);
        Observer.Observe('value', Format(Choice.AsInteger(), 0, 9));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
        Observer.Expect('value', '1');
        Observer.Expect('code', 'InvalidOptionString');
        Observer.Expect('text', '''TLNU enu value'' ist keine Option. Die vorhandenen Optionen sind: TLNU enu value US,TLNU enu other');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateStatement_SourceCaption_BothUnits_1033()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF B Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Choice := Choice::Mb;
        asserterror Evaluate(Choice, 'TLCF B one');
        GlobalLanguage(Saved);
        Observer.Observe('value', Format(Choice.AsInteger(), 0, 9));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
        Observer.Expect('value', '1');
        Observer.Expect('code', 'InvalidOptionString');
        Observer.Expect('text', '''TLCF B one'' is not an option. The existing options are: TLCF B one US,TLCF B two');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateStatement_SourceCaption_BothUnits_1031()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF B Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Mb;
        asserterror Evaluate(Choice, 'TLCF B one');
        GlobalLanguage(Saved);
        Observer.Observe('value', Format(Choice.AsInteger(), 0, 9));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
        Observer.Expect('value', '1');
        Observer.Expect('code', 'InvalidOptionString');
        Observer.Expect('text', '''TLCF B one'' ist keine Option. Die vorhandenen Optionen sind: TLCF B one DE,TLCF B two');
        Observer.Verify();
    end;
}
