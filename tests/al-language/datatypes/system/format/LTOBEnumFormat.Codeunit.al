// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: blank enum values (" " and "" names, with and without a Caption) at the first, middle and last position: Names(), Ordinals(), FromInteger, Format with every format number,
//        Evaluate (boolean and statement form, format 0, 2 and 9) and the error text of a rejected name.
// BC versions: 27, 28, 29

codeunit 56324 "LT OB Enum Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Desc(T: Text): Text
    var
        i: Integer;
        Code: Integer;
        R: Text;
    begin
        R := '[' + T + ']' + Format(StrLen(T));
        if StrLen(T) > 0 then begin
            R += ':';
            for i := 1 to StrLen(T) do begin
                if i > 4 then
                    break;
                Code := T[i];
                if i > 1 then
                    R += ',';
                R += Format(Code);
            end;
        end;
        exit(R);
    end;

    [Test]
    procedure EnumBlank_FS_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum FS".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum FS".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum FS".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum FS".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum FS".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FS".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FS".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum FS".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum FS".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum FS".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[ ]1:32');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[ ][ ][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[ ]1:32');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FSCap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum FS Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FS Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FS Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum FS Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[Cap0]4:67,97,112,48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[Cap0][Cap0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[Cap0]4:67,97,112,48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MS_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum MS".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum MS".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum MS".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum MS".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum MS".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MS".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MS".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum MS".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum MS".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum MS".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[ ]1:32');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[ ][ ][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[ ]1:32');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MSCap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum MS Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MS Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MS Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum MS Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[Cap1]4:67,97,112,49');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[Cap1][Cap1][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[Cap1]4:67,97,112,49');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LS_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum LS".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum LS".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum LS".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum LS".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum LS".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LS".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LS".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum LS".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum LS".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum LS".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[B]1:66');
        Observer.Expect('f2', '[ ]1:32');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[B][B][1][1]');
        Observer.Expect('f2_n', '[ ][ ][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[B]1:66');
        Observer.Expect('de2', '[ ]1:32');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LSCap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum LS Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LS Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LS Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum LS Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[B]1:66');
        Observer.Expect('f2', '[Cap2]4:67,97,112,50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[B][B][1][1]');
        Observer.Expect('f2_n', '[Cap2][Cap2][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[B]1:66');
        Observer.Expect('de2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FQ_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum FQ".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FQ".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FQ".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum FQ".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[0]1:48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[0][0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[0]1:48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FQCap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum FQ Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FQ Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum FQ Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum FQ Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[Cap0]4:67,97,112,48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[Cap0][Cap0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[Cap0]4:67,97,112,48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MQ_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum MQ".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MQ".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MQ".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum MQ".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[1]1:49');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[1][1][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[1]1:49');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MQCap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum MQ Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MQ Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum MQ Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum MQ Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[Cap1]4:67,97,112,49');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[Cap1][Cap1][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[Cap1]4:67,97,112,49');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LQ_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum LQ".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LQ".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LQ".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum LQ".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[B]1:66');
        Observer.Expect('f2', '[2]1:50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[B][B][1][1]');
        Observer.Expect('f2_n', '[2][2][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[B]1:66');
        Observer.Expect('de2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LQCap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum LQ Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LQ Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum LQ Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum LQ Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[B]1:66');
        Observer.Expect('f2', '[Cap2]4:67,97,112,50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[B][B][1][1]');
        Observer.Expect('f2_n', '[Cap2][Cap2][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[B]1:66');
        Observer.Expect('de2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS1_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum QS1".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS1".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS1".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum QS1".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[ ]1:32');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[2]1:50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[ ][ ][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[2][2][2][2]');
        Observer.Expect('de0', '[ ]1:32');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS1Cap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1 Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[Cap0]4:67,97,112,48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[Cap2]4:67,97,112,50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[Cap0][Cap0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[Cap2][Cap2][2][2]');
        Observer.Expect('de0', '[Cap0]4:67,97,112,48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS2_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum QS2".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS2".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS2".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum QS2".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[0]1:48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[ ]1:32');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[0][0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[ ][ ][2][2]');
        Observer.Expect('de0', '[0]1:48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[ ]1:32');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS2Cap_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2 Cap";
        Saved: Integer;
    begin
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(0);
        Observer.Observe('f0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(1);
        Observer.Observe('f1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(2);
        Observer.Observe('f2', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(3);
        Observer.Observe('f3', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(0);
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(1);
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(2);
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(0);
        Observer.Observe('de0', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(1);
        Observer.Observe('de1', Desc(Format(O)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(2);
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[Cap0]4:67,97,112,48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[Cap2]4:67,97,112,50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[Cap0][Cap0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[Cap2][Cap2][2][2]');
        Observer.Expect('de0', '[Cap0]4:67,97,112,48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;
}
