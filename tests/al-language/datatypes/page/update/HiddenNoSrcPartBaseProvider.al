// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures: HiddenNoSrcPartBaseProviderPages.al (codeunit 87248, pages 87271 to 87274), ALT Universal.
// Question (al-runner issue 10372): the base page itself declares the subform, a part linked to it through Provider, and a hidden part without a
//   source table that calls its own CurrPage.Update. Does OpenView or the call through a Variant change the answer of HiddenNoSrcPartBesideProvider.al?
// Test names: Hidden_BaseProvider_<route>_From<who asks>_<call>_<how the part is called>.
//   Routes: OpenEdit, OpenView. Who asks: Action = a host action, DrillDown and Validate = a trigger of a host control without a source field.
//   Calls: UpdateNoArgument = CurrPage.Update(), UpdateTrue, UpdateFalse, NoUpdate (the control). Direct = the text, Variant = Rec in a Variant.
// Steps: open, move to host row 2, move the subform to its second line, ask, read the line, the linked part and the host row, close.
// Result: on BC 28.5 every call gives exactly the triggers and values of its NoUpdate control: the subform stays on line 22, the linked part
//   on 202 and the host on row 2.
// Held constant: a Card host, both lists shown, the asking part never visible, a direct page variable call, no page extension.
// Not measured: OnValidate on OpenView beyond the one cell below; a host Update or SaveRecord beside the ask; a row trigger on OpenView.
// BC versions: 27, 28, 29

codeunit 87249 "HPB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        State: Codeunit "HPB State";
        Assert: Codeunit Assert;

    local procedure Initialize(Call: Integer; ViaVariant: Boolean)
    var
        Row: Record "ALT Universal";
        HostNo: Integer;
        LineNo: Integer;
    begin
        Row.DeleteAll();
        for HostNo := 1 to 2 do begin
            AddRow(HostNo, 0, false);
            for LineNo := 1 to 2 do begin
                AddRow(HostNo * 10 + LineNo, HostNo, false);
                AddRow(HostNo * 100 + LineNo, HostNo * 10 + LineNo, true);
            end;
        end;
        State.Set(Call, ViaVariant);
    end;

    local procedure AddRow(EntryNo: Integer; Parent: Integer; Detail: Boolean)
    var
        Row: Record "ALT Universal";
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row."Integer Field" := Parent;
        Row."Boolean Field" := Detail;
        Row."Text Field" := 'R' + Format(EntryNo);
        Row.Insert();
    end;

    // Mode 1 = OpenEdit, 2 = OpenView. Site 1 = action, 2 = OnDrillDown, 3 = OnValidate. Call 1 = none, 2 = Update(), 3 = true, 4 = false.
    local procedure Run(Mode: Integer; Site: Integer; Call: Integer; ViaVariant: Boolean): Text
    var
        Host: TestPage "HPB Card";
        Result: Text;
    begin
        Initialize(Call, ViaVariant);
        if Mode = 1 then
            Host.OpenEdit()
        else
            Host.OpenView();
        Result := 'open[' + State.Take() + ']';
        Result += ' move[' + Format(Host.GoToKey(2)) + ' ' + State.Take() + ']';
        Result += ' next[' + Format(Host.Lines.Next()) + ' ' + State.Take() + ']';
        ClearLastError();
        if TryAsk(Host, Site) then
            Result += ' ask[ok ' + State.Take() + ']'
        else
            Result += ' ask[' + GetLastErrorCode() + ': ' + GetLastErrorText() + ' ' + State.Take() + ']';
        Result += ' line[' + Host.Lines.LineNo.Value() + ' ' + Host.Lines.LineText.Value() + ']';
        Result += ' detail[' + Host.Detail.DetailNo.Value() + ' ' + Host.Detail.DetailText.Value() + ']';
        Result += ' host[' + Host.RowNo.Value() + ']';
        Result += ' read[' + State.Take() + ']';
        Host.Close();
        Result += ' close[' + State.Take() + ']';
        exit(Result);
    end;

    [TryFunction]
    local procedure TryAsk(var Host: TestPage "HPB Card"; Site: Integer)
    begin
        case Site of
            1:
                Host.Ask.Invoke();
            2:
                Host.AskDrill.Drilldown();
            3:
                Host.AskValidate.SetValue('x');
        end;
    end;

    local procedure Verify(Mode: Integer; Site: Integer; Call: Integer; ViaVariant: Boolean)
    var
        Ask: Text;
    begin
        case Site of
            1:
                Ask := 'Hr;Act;Ps;Pu;End;Hr;Hr;Hc;L22;L21;L22;L22;Lc22;D202;D202;Dc202;';
            2:
                Ask := 'Drl;Ps;Pu;End;';
            3:
                Ask := 'Val;Ps;Pu;End;';
        end;
        Assert.AreEqual(
            'open[Ho;Hr;Hc;L11;L12;L11;L11;Lc11;D101;D101;Dc101;] move[Yes Hr;Hc;Hr;Hc;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]' +
            ' next[Yes L22;L22;Lc22;D202;D202;Dc202;] ask[ok ' + Ask + '] line[22 R22] detail[202 R202] host[2] read[] close[]',
            Run(Mode, Site, Call, ViaVariant), 'subform line, linked part, host row and triggers');
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_NoUpdate_Direct()
    begin
        Verify(1, 1, 1, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_UpdateNoArgument_Direct()
    begin
        Verify(1, 1, 2, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_UpdateTrue_Direct()
    begin
        Verify(1, 1, 3, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_UpdateFalse_Direct()
    begin
        Verify(1, 1, 4, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_NoUpdate_Variant()
    begin
        Verify(1, 1, 1, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_UpdateNoArgument_Variant()
    begin
        Verify(1, 1, 2, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_UpdateTrue_Variant()
    begin
        Verify(1, 1, 3, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromAction_UpdateFalse_Variant()
    begin
        Verify(1, 1, 4, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_NoUpdate_Direct()
    begin
        Verify(2, 1, 1, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_UpdateNoArgument_Direct()
    begin
        Verify(2, 1, 2, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_UpdateTrue_Direct()
    begin
        Verify(2, 1, 3, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_UpdateFalse_Direct()
    begin
        Verify(2, 1, 4, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_NoUpdate_Variant()
    begin
        Verify(2, 1, 1, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_UpdateNoArgument_Variant()
    begin
        Verify(2, 1, 2, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_UpdateTrue_Variant()
    begin
        Verify(2, 1, 3, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromAction_UpdateFalse_Variant()
    begin
        Verify(2, 1, 4, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_NoUpdate_Direct()
    begin
        Verify(1, 2, 1, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_UpdateNoArgument_Direct()
    begin
        Verify(1, 2, 2, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_UpdateTrue_Direct()
    begin
        Verify(1, 2, 3, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_UpdateFalse_Direct()
    begin
        Verify(1, 2, 4, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_NoUpdate_Variant()
    begin
        Verify(1, 2, 1, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_UpdateNoArgument_Variant()
    begin
        Verify(1, 2, 2, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_UpdateTrue_Variant()
    begin
        Verify(1, 2, 3, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromDrillDown_UpdateFalse_Variant()
    begin
        Verify(1, 2, 4, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_NoUpdate_Direct()
    begin
        Verify(2, 2, 1, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_UpdateNoArgument_Direct()
    begin
        Verify(2, 2, 2, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_UpdateTrue_Direct()
    begin
        Verify(2, 2, 3, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_UpdateFalse_Direct()
    begin
        Verify(2, 2, 4, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_NoUpdate_Variant()
    begin
        Verify(2, 2, 1, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_UpdateNoArgument_Variant()
    begin
        Verify(2, 2, 2, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_UpdateTrue_Variant()
    begin
        Verify(2, 2, 3, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromDrillDown_UpdateFalse_Variant()
    begin
        Verify(2, 2, 4, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_NoUpdate_Direct()
    begin
        Verify(1, 3, 1, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_UpdateNoArgument_Direct()
    begin
        Verify(1, 3, 2, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_UpdateTrue_Direct()
    begin
        Verify(1, 3, 3, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_UpdateFalse_Direct()
    begin
        Verify(1, 3, 4, false);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_NoUpdate_Variant()
    begin
        Verify(1, 3, 1, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_UpdateNoArgument_Variant()
    begin
        Verify(1, 3, 2, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_UpdateTrue_Variant()
    begin
        Verify(1, 3, 3, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenEdit_FromValidate_UpdateFalse_Variant()
    begin
        Verify(1, 3, 4, true);
    end;

    [Test]
    procedure Hidden_BaseProvider_OpenView_FromValidate_UpdateFalse_Direct()
    begin
        Verify(2, 3, 4, false);
    end;
}
