// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: blank enum values (" " and "" names, with and without a Caption) at the first, middle and last position: Names(), Ordinals(), FromInteger, Format with every format number,
//        Evaluate (boolean and statement form, format 0, 2 and 9) and the error text of a rejected name.
// BC versions: 27, 28, 29

codeunit 67805 "LT OB Enum"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Nul(): Text
    var
        C: Char;
        T: Text;
    begin
        C := 0;
        T := '';
        T += C;
        exit(T);
    end;

    [TryFunction]
    local procedure TryEvFS(Txt: Text; var V: Enum "LT OB Enum FS")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_FS_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvFS('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFS(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFS(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFS('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|0');
        Observer.Expect('ev_sp', 'Yes|0');
        Observer.Expect('ev_sp2', 'Yes|0');
        Observer.Expect('ev_nul', 'Yes|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'ok|0');
        Observer.Expect('st_sp', 'ok|0');
        Observer.Expect('st_nul', 'ok|0');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are:  ,A,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FS_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|0');
        Observer.Expect('evf2_empty', 'Yes|0');
        Observer.Expect('evf9_empty', 'Yes|0');
        Observer.Expect('evf0_sp', 'Yes|0');
        Observer.Expect('evf2_sp', 'Yes|0');
        Observer.Expect('evf9_sp', 'Yes|0');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvFSCap(Txt: Text; var V: Enum "LT OB Enum FS Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_FSCap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvFSCap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFSCap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFSCap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFSCap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|0');
        Observer.Expect('ev_sp', 'Yes|0');
        Observer.Expect('ev_sp2', 'Yes|0');
        Observer.Expect('ev_nul', 'Yes|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'ok|0');
        Observer.Expect('st_sp', 'ok|0');
        Observer.Expect('st_nul', 'ok|0');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: Cap0,A,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FSCap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|0');
        Observer.Expect('evf2_empty', 'Yes|0');
        Observer.Expect('evf9_empty', 'Yes|0');
        Observer.Expect('evf0_sp', 'Yes|0');
        Observer.Expect('evf2_sp', 'Yes|0');
        Observer.Expect('evf9_sp', 'Yes|0');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvMS(Txt: Text; var V: Enum "LT OB Enum MS")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_MS_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvMS('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMS(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMS(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMS('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|1');
        Observer.Expect('ev_sp', 'Yes|1');
        Observer.Expect('ev_sp2', 'Yes|1');
        Observer.Expect('ev_nul', 'Yes|1');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'ok|1');
        Observer.Expect('st_sp', 'ok|1');
        Observer.Expect('st_nul', 'ok|1');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A, ,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MS_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|1');
        Observer.Expect('evf2_empty', 'Yes|1');
        Observer.Expect('evf9_empty', 'Yes|1');
        Observer.Expect('evf0_sp', 'Yes|1');
        Observer.Expect('evf2_sp', 'Yes|1');
        Observer.Expect('evf9_sp', 'Yes|1');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvMSCap(Txt: Text; var V: Enum "LT OB Enum MS Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_MSCap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvMSCap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMSCap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMSCap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMSCap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|1');
        Observer.Expect('ev_sp', 'Yes|1');
        Observer.Expect('ev_sp2', 'Yes|1');
        Observer.Expect('ev_nul', 'Yes|1');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'ok|1');
        Observer.Expect('st_sp', 'ok|1');
        Observer.Expect('st_nul', 'ok|1');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A,Cap1,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MSCap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|1');
        Observer.Expect('evf2_empty', 'Yes|1');
        Observer.Expect('evf9_empty', 'Yes|1');
        Observer.Expect('evf0_sp', 'Yes|1');
        Observer.Expect('evf2_sp', 'Yes|1');
        Observer.Expect('evf9_sp', 'Yes|1');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvLS(Txt: Text; var V: Enum "LT OB Enum LS")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_LS_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvLS('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLS(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLS(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLS('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|2');
        Observer.Expect('ev_sp', 'Yes|2');
        Observer.Expect('ev_sp2', 'Yes|2');
        Observer.Expect('ev_nul', 'Yes|2');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'ok|2');
        Observer.Expect('st_sp', 'ok|2');
        Observer.Expect('st_nul', 'ok|2');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A,B, ');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LS_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|2');
        Observer.Expect('evf2_empty', 'Yes|2');
        Observer.Expect('evf9_empty', 'Yes|2');
        Observer.Expect('evf0_sp', 'Yes|2');
        Observer.Expect('evf2_sp', 'Yes|2');
        Observer.Expect('evf9_sp', 'Yes|2');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvLSCap(Txt: Text; var V: Enum "LT OB Enum LS Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_LSCap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvLSCap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLSCap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLSCap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLSCap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|2');
        Observer.Expect('ev_sp', 'Yes|2');
        Observer.Expect('ev_sp2', 'Yes|2');
        Observer.Expect('ev_nul', 'Yes|2');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'ok|2');
        Observer.Expect('st_sp', 'ok|2');
        Observer.Expect('st_nul', 'ok|2');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A,B,Cap2');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LSCap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|2');
        Observer.Expect('evf2_empty', 'Yes|2');
        Observer.Expect('evf9_empty', 'Yes|2');
        Observer.Expect('evf0_sp', 'Yes|2');
        Observer.Expect('evf2_sp', 'Yes|2');
        Observer.Expect('evf9_sp', 'Yes|2');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvFQ(Txt: Text; var V: Enum "LT OB Enum FQ")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_FQ_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvFQ('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFQ(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFQ(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFQ('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|0');
        Observer.Expect('ev_sp', 'Yes|0');
        Observer.Expect('ev_sp2', 'Yes|0');
        Observer.Expect('ev_nul', 'Yes|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'ok|0');
        Observer.Expect('st_sp', 'ok|0');
        Observer.Expect('st_nul', 'ok|0');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: ,A,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FQ_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|0');
        Observer.Expect('evf2_empty', 'Yes|0');
        Observer.Expect('evf9_empty', 'Yes|0');
        Observer.Expect('evf0_sp', 'Yes|0');
        Observer.Expect('evf2_sp', 'Yes|0');
        Observer.Expect('evf9_sp', 'Yes|0');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvFQCap(Txt: Text; var V: Enum "LT OB Enum FQ Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_FQCap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvFQCap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFQCap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFQCap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvFQCap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'No|1');
        Observer.Expect('ev_sp', 'No|1');
        Observer.Expect('ev_sp2', 'No|1');
        Observer.Expect('ev_nul', 'No|1');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'err:InvalidOptionString|1');
        Observer.Expect('st_empty_text', ''''' is not an option. The existing options are: Cap0,A,B');
        Observer.Expect('st_sp', 'err:InvalidOptionString|1');
        Observer.Expect('st_sp_text', ''' '' is not an option. The existing options are: Cap0,A,B');
        Observer.Expect('st_nul', 'err:InvalidOptionString|1');
        Observer.Expect('st_nul_text', '''\u0000'' is not an option. The existing options are: Cap0,A,B');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: Cap0,A,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FQCap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'No|1');
        Observer.Expect('evf2_empty', 'No|1');
        Observer.Expect('evf9_empty', 'No|1');
        Observer.Expect('evf0_sp', 'No|1');
        Observer.Expect('evf2_sp', 'No|1');
        Observer.Expect('evf9_sp', 'No|1');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvMQ(Txt: Text; var V: Enum "LT OB Enum MQ")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_MQ_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvMQ('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMQ(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMQ(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMQ('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|1');
        Observer.Expect('ev_sp', 'Yes|1');
        Observer.Expect('ev_sp2', 'Yes|1');
        Observer.Expect('ev_nul', 'Yes|1');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'ok|1');
        Observer.Expect('st_sp', 'ok|1');
        Observer.Expect('st_nul', 'ok|1');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A,,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MQ_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|1');
        Observer.Expect('evf2_empty', 'Yes|1');
        Observer.Expect('evf9_empty', 'Yes|1');
        Observer.Expect('evf0_sp', 'Yes|1');
        Observer.Expect('evf2_sp', 'Yes|1');
        Observer.Expect('evf9_sp', 'Yes|1');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvMQCap(Txt: Text; var V: Enum "LT OB Enum MQ Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_MQCap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvMQCap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMQCap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMQCap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvMQCap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'No|0');
        Observer.Expect('ev_sp', 'No|0');
        Observer.Expect('ev_sp2', 'No|0');
        Observer.Expect('ev_nul', 'No|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'err:InvalidOptionString|0');
        Observer.Expect('st_empty_text', ''''' is not an option. The existing options are: A,Cap1,B');
        Observer.Expect('st_sp', 'err:InvalidOptionString|0');
        Observer.Expect('st_sp_text', ''' '' is not an option. The existing options are: A,Cap1,B');
        Observer.Expect('st_nul', 'err:InvalidOptionString|0');
        Observer.Expect('st_nul_text', '''\u0000'' is not an option. The existing options are: A,Cap1,B');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A,Cap1,B');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MQCap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'No|0');
        Observer.Expect('evf2_empty', 'No|0');
        Observer.Expect('evf9_empty', 'No|0');
        Observer.Expect('evf0_sp', 'No|0');
        Observer.Expect('evf2_sp', 'No|0');
        Observer.Expect('evf9_sp', 'No|0');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvLQ(Txt: Text; var V: Enum "LT OB Enum LQ")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_LQ_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvLQ('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLQ(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLQ(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLQ('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|2');
        Observer.Expect('ev_sp', 'Yes|2');
        Observer.Expect('ev_sp2', 'Yes|2');
        Observer.Expect('ev_nul', 'Yes|2');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'ok|2');
        Observer.Expect('st_sp', 'ok|2');
        Observer.Expect('st_nul', 'ok|2');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A,B,');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LQ_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|2');
        Observer.Expect('evf2_empty', 'Yes|2');
        Observer.Expect('evf9_empty', 'Yes|2');
        Observer.Expect('evf0_sp', 'Yes|2');
        Observer.Expect('evf2_sp', 'Yes|2');
        Observer.Expect('evf9_sp', 'Yes|2');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvLQCap(Txt: Text; var V: Enum "LT OB Enum LQ Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_LQCap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvLQCap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLQCap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLQCap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvLQCap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'No|0');
        Observer.Expect('ev_sp', 'No|0');
        Observer.Expect('ev_sp2', 'No|0');
        Observer.Expect('ev_nul', 'No|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|0');
        Observer.Expect('st_empty', 'err:InvalidOptionString|0');
        Observer.Expect('st_empty_text', ''''' is not an option. The existing options are: A,B,Cap2');
        Observer.Expect('st_sp', 'err:InvalidOptionString|0');
        Observer.Expect('st_sp_text', ''' '' is not an option. The existing options are: A,B,Cap2');
        Observer.Expect('st_nul', 'err:InvalidOptionString|0');
        Observer.Expect('st_nul_text', '''\u0000'' is not an option. The existing options are: A,B,Cap2');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|0');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: A,B,Cap2');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LQCap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'No|0');
        Observer.Expect('evf2_empty', 'No|0');
        Observer.Expect('evf9_empty', 'No|0');
        Observer.Expect('evf0_sp', 'No|0');
        Observer.Expect('evf2_sp', 'No|0');
        Observer.Expect('evf9_sp', 'No|0');
        Observer.Expect('evf0_A', 'Yes|0');
        Observer.Expect('evf2_A', 'Yes|0');
        Observer.Expect('evf9_A', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvQS1(Txt: Text; var V: Enum "LT OB Enum QS1")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_QS1_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvQS1('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS1(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS1(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS1('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|0');
        Observer.Expect('ev_sp', 'Yes|0');
        Observer.Expect('ev_sp2', 'Yes|0');
        Observer.Expect('ev_nul', 'Yes|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'ok|0');
        Observer.Expect('st_sp', 'ok|0');
        Observer.Expect('st_nul', 'ok|0');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are:  ,A,');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS1_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|0');
        Observer.Expect('evf2_empty', 'Yes|0');
        Observer.Expect('evf9_empty', 'Yes|0');
        Observer.Expect('evf0_sp', 'Yes|0');
        Observer.Expect('evf2_sp', 'Yes|0');
        Observer.Expect('evf9_sp', 'Yes|0');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvQS1Cap(Txt: Text; var V: Enum "LT OB Enum QS1 Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_QS1Cap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1 Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvQS1Cap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS1Cap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS1Cap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS1Cap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|0');
        Observer.Expect('ev_sp', 'Yes|0');
        Observer.Expect('ev_sp2', 'Yes|0');
        Observer.Expect('ev_nul', 'Yes|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'ok|0');
        Observer.Expect('st_sp', 'ok|0');
        Observer.Expect('st_nul', 'ok|0');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: Cap0,A,Cap2');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS1Cap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1 Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|0');
        Observer.Expect('evf2_empty', 'Yes|0');
        Observer.Expect('evf9_empty', 'Yes|0');
        Observer.Expect('evf0_sp', 'Yes|0');
        Observer.Expect('evf2_sp', 'Yes|0');
        Observer.Expect('evf9_sp', 'Yes|0');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvQS2(Txt: Text; var V: Enum "LT OB Enum QS2")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_QS2_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvQS2('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS2(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS2(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS2('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|0');
        Observer.Expect('ev_sp', 'Yes|0');
        Observer.Expect('ev_sp2', 'Yes|0');
        Observer.Expect('ev_nul', 'Yes|0');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'ok|0');
        Observer.Expect('st_sp', 'ok|0');
        Observer.Expect('st_nul', 'ok|0');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: ,A, ');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS2_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|0');
        Observer.Expect('evf2_empty', 'Yes|0');
        Observer.Expect('evf9_empty', 'Yes|0');
        Observer.Expect('evf0_sp', 'Yes|0');
        Observer.Expect('evf2_sp', 'Yes|0');
        Observer.Expect('evf9_sp', 'Yes|0');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvQS2Cap(Txt: Text; var V: Enum "LT OB Enum QS2 Cap")
    begin
        Evaluate(V, Txt);
    end;

    [Test]
    procedure EnumBlank_QS2Cap_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2 Cap";
    begin
        O := O::A;
        Observer.Observe('ev_empty', Format(Evaluate(O, '')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp', Format(Evaluate(O, ' ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_sp2', Format(Evaluate(O, '  ')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_nul', Format(Evaluate(O, Nul())) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_z', Format(Evaluate(O, '0')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_one', Format(Evaluate(O, '1')) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('ev_A', Format(Evaluate(O, 'A')) + '|' + Format(O, 0, 2));
        O := O::A;
        ClearLastError();
        if TryEvQS2Cap('', O) then
            Observer.Observe('st_empty', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_empty', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_empty_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS2Cap(' ', O) then
            Observer.Observe('st_sp', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_sp', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_sp_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS2Cap(Nul(), O) then
            Observer.Observe('st_nul', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_nul', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_nul_text', GetLastErrorText());
        end;
        O := O::A;
        ClearLastError();
        if TryEvQS2Cap('zzz', O) then
            Observer.Observe('st_zzz', 'ok|' + Format(O, 0, 2))
        else begin
            Observer.Observe('st_zzz', 'err:' + GetLastErrorCode() + '|' + Format(O, 0, 2));
            Observer.Observe('st_zzz_text', GetLastErrorText());
        end;
        Observer.Expect('ev_empty', 'Yes|2');
        Observer.Expect('ev_sp', 'Yes|2');
        Observer.Expect('ev_sp2', 'Yes|2');
        Observer.Expect('ev_nul', 'Yes|2');
        Observer.Expect('ev_z', 'Yes|0');
        Observer.Expect('ev_one', 'Yes|1');
        Observer.Expect('ev_A', 'Yes|1');
        Observer.Expect('st_empty', 'ok|2');
        Observer.Expect('st_sp', 'ok|2');
        Observer.Expect('st_nul', 'ok|2');
        Observer.Expect('st_zzz', 'err:InvalidOptionString|1');
        Observer.Expect('st_zzz_text', '''zzz'' is not an option. The existing options are: Cap0,A,Cap2');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS2Cap_EvaluateFormat()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2 Cap";
    begin
        O := O::A;
        Observer.Observe('evf0_empty', Format(Evaluate(O, '', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_empty', Format(Evaluate(O, '', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_empty', Format(Evaluate(O, '', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_sp', Format(Evaluate(O, ' ', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_sp', Format(Evaluate(O, ' ', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_sp', Format(Evaluate(O, ' ', 9)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf0_A', Format(Evaluate(O, 'A', 0)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf2_A', Format(Evaluate(O, 'A', 2)) + '|' + Format(O, 0, 2));
        O := O::A;
        Observer.Observe('evf9_A', Format(Evaluate(O, 'A', 9)) + '|' + Format(O, 0, 2));
        Observer.Expect('evf0_empty', 'Yes|2');
        Observer.Expect('evf2_empty', 'Yes|2');
        Observer.Expect('evf9_empty', 'Yes|2');
        Observer.Expect('evf0_sp', 'Yes|2');
        Observer.Expect('evf2_sp', 'Yes|2');
        Observer.Expect('evf9_sp', 'Yes|2');
        Observer.Expect('evf0_A', 'Yes|1');
        Observer.Expect('evf2_A', 'Yes|1');
        Observer.Expect('evf9_A', 'Yes|1');
        Observer.Verify();
    end;

}
