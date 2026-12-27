// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-updatepropagation-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// BC versions: 27.5+
//
// Area: a Card or Document opens on a stored row, and the value a part's SubPageLink puts on its blank line fails its validation in the
//   table (al-runner issue 7392). "PGA LV Link Validate Hosts" (codeunit 64753) measures the failing part alone; this file measures what is
//   around it, every cell on both hosts:
//   - the test types another value, the same value or a blank one into the host field the link reads (and when the host's row is stored), or an action changes it;
//   - a second, third or fifth part before or after it: linked or not, with rows or without, one that fails too, one in the FactBoxes area;
//   - the same part in the FactBoxes area, alone, with a lines part or with a second FactBox, as ListPart and CardPart, where BC validates nothing until the test calls New (with a refused value New ends the test: not recorded);
//   - another row of the host, with another or the same link value, a filter on the host, an update of the part itself and a filter with that part in the FactBoxes area, and a filter that leaves no row in a second part;
//   - a link value the TableRelation of the field refuses;
//   - Editable of the host's fields, and an action whose code changes Rec and saves;
//   - two link fields of the key. BC validates them in the order of the key: that order, the field numbers and the order in the
//     SubPageLink differ here (KindFirstInKey_ and CodeFirstInKey_ tests).
//   - AutoSplitKey and DelayedInsert: a part that sets neither or one of them, in the FactBoxes area, with a TableRelation that finds no row
//     and beside a second part with other properties; all parts of the tests above set both;
//   - Update and SaveRecord of a FactBox part in its own OnNewRecord and OnAfterGetCurrRecord while the host opens;
//   - Next after the test typed into the last row of a part beside the failed one;
//   - a line added or stored while the host is open: a refresh, other host rows, a filter, two lines, a deleted line (LineInserted_, LineStored_);
//   - the host's row is stored at the first call on any part after the test typed into the host (HostTyped_);
//   - a link field outside the primary key, with a lower field number than the key field.
// Observed: each step is a [TryFunction]; per step ok or the error, and the log (V and K = the OnValidate of the link fields, NEW and AGCR = the part's OnNewRecord and
//   OnAfterGetCurrRecord, Q. = the other part); at the end the stored rows.
// The parts log only for the test that opened them (AddFrom): BC may run the triggers of a part of an earlier test's page once more.
// local object: the pages, their links and the validation of the linked fields are what the tests check
codeunit 56000 "PGF Failed Link Beside Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        LinkLog: Codeunit "PGF Link Log";

    local procedure Initialize()
    var
        LinkRow: Record "PGF Link Row";
        QuietRow: Record "PGF Quiet Row";
        KnownCode: Record "PGF Known Code";
        RelationRow: Record "PGF Relation Row";
        KindFirstRow: Record "PGF Kind First Row";
        CodeFirstRow: Record "PGF Code First Row";
        LowKindRow: Record "PGF Low Kind Row";
        HostRow: Record "PGF Host Row";
    begin
        Observer.Discard();
        LinkRow.DeleteAll();
        QuietRow.DeleteAll();
        KnownCode.DeleteAll();
        RelationRow.DeleteAll();
        KindFirstRow.DeleteAll();
        CodeFirstRow.DeleteAll();
        LowKindRow.DeleteAll();
        HostRow.DeleteAll();
    end;

    local procedure Seed(Refused: Text; Rows: Text)
    var
        HostRow: Record "PGF Host Row";
        LinkRow: Record "PGF Link Row";
        QuietRow: Record "PGF Quiet Row";
        KnownCode: Record "PGF Known Code";
        i: Integer;
    begin
        HostRow."Code" := 'H1';
        HostRow.Note := 'note 1';
        HostRow.Kind := 'K1';
        HostRow.Insert();
        case Rows of
            'L':
                begin
                    LinkRow."Head Code" := 'K9';
                    LinkRow."Line No." := 10000;
                    LinkRow.Descr := 'stored';
                    LinkRow.Insert();
                end;
            'Q':
                for i := 1 to 2 do begin
                    QuietRow."Head Code" := 'H1';
                    QuietRow."Line No." := i * 10000;
                    QuietRow.Descr := 'quiet ' + Format(i);
                    QuietRow.Insert();
                end;
            'H':
                begin
                    HostRow."Code" := 'H2';
                    HostRow.Insert();
                end;
            'R':
                begin
                    KnownCode."Code" := 'H1';
                    KnownCode.Insert();
                end;
        end;
        LinkLog.Reset(Refused);
    end;

    local procedure ObserveStep(StepName: Text; Succeeded: Boolean; Result: Text)
    begin
        if Succeeded then
            Observer.Observe(StepName, 'ok ' + Result)
        else
            Observer.ObserveError(StepName);
        Observer.Observe('log-' + StepName, LinkLog.Take());
    end;

    local procedure QuietStored() Stored: Text
    var
        QuietRow: Record "PGF Quiet Row";
    begin
        if QuietRow.FindSet() then
            repeat
                Stored += QuietRow.Descr + ';';
            until QuietRow.Next() = 0;
    end;

    local procedure ObserveEnd()
    var
        HostRow: Record "PGF Host Row";
        LinkRow: Record "PGF Link Row";
        QuietRow: Record "PGF Quiet Row";
        RelationRow: Record "PGF Relation Row";
        Stored: Text;
    begin
        Observer.Observe('log-close', LinkLog.Take());
        if HostRow.FindSet() then
            repeat
                Stored += HostRow."Code" + ':' + HostRow.Note + ':' + HostRow.Kind + ';';
            until HostRow.Next() = 0;
        if LinkRow.FindSet() then
            repeat
                Stored += 'L' + LinkRow."Head Code" + ':' + Format(LinkRow."Line No.") + ':' + LinkRow.Descr + ':' + LinkRow.Kind + ';';
            until LinkRow.Next() = 0;
        if QuietRow.FindSet() then
            repeat
                Stored += 'Q' + QuietRow."Head Code" + ':' + Format(QuietRow."Line No.") + ':' + QuietRow.Descr + ';';
            until QuietRow.Next() = 0;
        if RelationRow.FindSet() then
            repeat
                Stored += 'R' + RelationRow."Head Code" + ':' + Format(RelationRow."Line No.") + ':' + RelationRow.Descr + ';';
            until RelationRow.Next() = 0;
        Observer.Observe('stored', Stored);
    end;

    [TryFunction]
    local procedure TryStep1(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep2(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep3(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K9');
    end;

    [TryFunction]
    local procedure TryStep4(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep5(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K8');
    end;

    [TryFunction]
    local procedure TryStep6(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep7(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K1');
    end;

    [TryFunction]
    local procedure TryStep8(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryStep9(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryStep10(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.New();
    end;

    [TryFunction]
    local procedure TryStep11(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep12(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep13(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep14(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('');
    end;

    [TryFunction]
    local procedure TryStep15(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep16(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.ChangeKind.Invoke();
    end;

    [TryFunction]
    local procedure TryStep17(var P: TestPage "PGF Card Second Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep18(var P: TestPage "PGF Card Second Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep19(var P: TestPage "PGF Card Second Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K2');
    end;

    [TryFunction]
    local procedure TryStep20(var P: TestPage "PGF Card Second Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep21(var P: TestPage "PGF Card Second Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K1');
    end;

    [TryFunction]
    local procedure TryStep22(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep23(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep24(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep25(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep26(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep27(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.ChangeNote.Invoke();
    end;

    [TryFunction]
    local procedure TryStep28(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        Result := P.Note.Value();
    end;

    [TryFunction]
    local procedure TryStep29(var P: TestPage "PGF Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.SaveNote.Invoke();
    end;

    [TryFunction]
    local procedure TryStep30(var P: TestPage "PGF Card Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep31(var P: TestPage "PGF Card Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K9');
    end;

    [TryFunction]
    local procedure TryStep32(var P: TestPage "PGF Card Kind Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep33(var P: TestPage "PGF Card Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep34(var P: TestPage "PGF Card Kind Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep35(var P: TestPage "PGF Card Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep36(var P: TestPage "PGF Card Lines Only"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep37(var P: TestPage "PGF Card Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep38(var P: TestPage "PGF Card Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep39(var P: TestPage "PGF Card Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep40(var P: TestPage "PGF Card Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep41(var P: TestPage "PGF Card Lines Only"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep42(var P: TestPage "PGF Card Lines Only"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep43(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep44(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep45(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep46(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep47(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep48(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep49(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep50(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep51(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep52(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Previous());
    end;

    [TryFunction]
    local procedure TryStep53(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep54(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep55(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.New();
    end;

    [TryFunction]
    local procedure TryStep56(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep57(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep58(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep59(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep60(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep61(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep62(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep63(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep64(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep65(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Previous());
    end;

    [TryFunction]
    local procedure TryStep66(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep67(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep68(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.New();
    end;

    [TryFunction]
    local procedure TryStep69(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep70(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep71(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep72(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep73(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep74(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep75(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep76(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep77(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep78(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep79(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep80(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep81(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep82(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep83(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep84(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep85(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep86(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep87(var P: TestPage "PGF Card Four Parts"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep88(var P: TestPage "PGF Card Four Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep89(var P: TestPage "PGF Card Four Parts"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep90(var P: TestPage "PGF Card Four Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep91(var P: TestPage "PGF Card Four Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet3.Last());
    end;

    [TryFunction]
    local procedure TryStep92(var P: TestPage "PGF Card Both Fail"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep93(var P: TestPage "PGF Card Both Fail"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep94(var P: TestPage "PGF Card Both Fail"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep95(var P: TestPage "PGF Card Both Fail"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines2.Last());
    end;

    [TryFunction]
    local procedure TryStep96(var P: TestPage "PGF Card Both Fail"; var Result: Text)
    begin
        Result := '';
        P.Lines2.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep97(var P: TestPage "PGF Card Kind After"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep98(var P: TestPage "PGF Card Kind After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep99(var P: TestPage "PGF Card Kind After"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep100(var P: TestPage "PGF Card Kind After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines2.Last());
    end;

    [TryFunction]
    local procedure TryStep101(var P: TestPage "PGF Card Kind After"; var Result: Text)
    begin
        Result := '';
        P.Lines2.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep102(var P: TestPage "PGF Card Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep103(var P: TestPage "PGF Card Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep104(var P: TestPage "PGF Card Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep105(var P: TestPage "PGF Card Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep106(var P: TestPage "PGF Card Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep107(var P: TestPage "PGF Card Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep108(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep109(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep110(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep111(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep112(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep113(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep114(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep115(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryStep116(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryStep117(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Previous());
    end;

    [TryFunction]
    local procedure TryStep118(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep119(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep120(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep121(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.New();
    end;

    [TryFunction]
    local procedure TryStep122(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.New();
    end;

    [TryFunction]
    local procedure TryStep123(var P: TestPage "PGF Card Relation Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep124(var P: TestPage "PGF Card Relation Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep125(var P: TestPage "PGF Card Relation Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep126(var P: TestPage "PGF Card Relation Link"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep127(var P: TestPage "PGF Card Relation Link"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep128(var P: TestPage "PGF Card Relation Quiet"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep129(var P: TestPage "PGF Card Relation Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep130(var P: TestPage "PGF Card Relation Quiet"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep131(var P: TestPage "PGF Card Relation Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep132(var P: TestPage "PGF Card Relation Quiet"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep133(var P: TestPage "PGF Card Kind First LK"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep134(var P: TestPage "PGF Card Kind First LK"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep135(var P: TestPage "PGF Card Kind First LC"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep136(var P: TestPage "PGF Card Kind First LC"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep137(var P: TestPage "PGF Card Code First LK"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep138(var P: TestPage "PGF Card Code First LK"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep139(var P: TestPage "PGF Card Code First LC"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep140(var P: TestPage "PGF Card Code First LC"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep141(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep142(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep143(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K9');
    end;

    [TryFunction]
    local procedure TryStep144(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep145(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K8');
    end;

    [TryFunction]
    local procedure TryStep146(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep147(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K1');
    end;

    [TryFunction]
    local procedure TryStep148(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryStep149(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryStep150(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.New();
    end;

    [TryFunction]
    local procedure TryStep151(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep152(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep153(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep154(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('');
    end;

    [TryFunction]
    local procedure TryStep155(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep156(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.ChangeKind.Invoke();
    end;

    [TryFunction]
    local procedure TryStep157(var P: TestPage "PGF Document Second Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep158(var P: TestPage "PGF Document Second Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep159(var P: TestPage "PGF Document Second Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K2');
    end;

    [TryFunction]
    local procedure TryStep160(var P: TestPage "PGF Document Second Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep161(var P: TestPage "PGF Document Second Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K1');
    end;

    [TryFunction]
    local procedure TryStep162(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep163(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep164(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep165(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep166(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep167(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        P.ChangeNote.Invoke();
    end;

    [TryFunction]
    local procedure TryStep168(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        Result := P.Note.Value();
    end;

    [TryFunction]
    local procedure TryStep169(var P: TestPage "PGF Document Const Link"; var Result: Text)
    begin
        Result := '';
        P.SaveNote.Invoke();
    end;

    [TryFunction]
    local procedure TryStep170(var P: TestPage "PGF Document Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep171(var P: TestPage "PGF Document Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K9');
    end;

    [TryFunction]
    local procedure TryStep172(var P: TestPage "PGF Document Kind Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep173(var P: TestPage "PGF Document Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep174(var P: TestPage "PGF Document Kind Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep175(var P: TestPage "PGF Document Kind Quiet"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep176(var P: TestPage "PGF Document Lines Only"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep177(var P: TestPage "PGF Document Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep178(var P: TestPage "PGF Document Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep179(var P: TestPage "PGF Document Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep180(var P: TestPage "PGF Document Lines Only"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep181(var P: TestPage "PGF Document Lines Only"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep182(var P: TestPage "PGF Document Lines Only"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep183(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep184(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep185(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep186(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep187(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep188(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep189(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep190(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep191(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep192(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Previous());
    end;

    [TryFunction]
    local procedure TryStep193(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep194(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep195(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.New();
    end;

    [TryFunction]
    local procedure TryStep196(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep197(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep198(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep199(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep200(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep201(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep202(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep203(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep204(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep205(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Previous());
    end;

    [TryFunction]
    local procedure TryStep206(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep207(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep208(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.New();
    end;

    [TryFunction]
    local procedure TryStep209(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep210(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep211(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep212(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep213(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep214(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep215(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep216(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep217(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep218(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep219(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep220(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep221(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep222(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep223(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.First());
    end;

    [TryFunction]
    local procedure TryStep224(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep225(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep226(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Next());
    end;

    [TryFunction]
    local procedure TryStep227(var P: TestPage "PGF Document Four Parts"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep228(var P: TestPage "PGF Document Four Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep229(var P: TestPage "PGF Document Four Parts"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep230(var P: TestPage "PGF Document Four Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep231(var P: TestPage "PGF Document Four Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet3.Last());
    end;

    [TryFunction]
    local procedure TryStep232(var P: TestPage "PGF Document Both Fail"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep233(var P: TestPage "PGF Document Both Fail"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep234(var P: TestPage "PGF Document Both Fail"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep235(var P: TestPage "PGF Document Both Fail"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines2.Last());
    end;

    [TryFunction]
    local procedure TryStep236(var P: TestPage "PGF Document Both Fail"; var Result: Text)
    begin
        Result := '';
        P.Lines2.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep237(var P: TestPage "PGF Document Kind After"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep238(var P: TestPage "PGF Document Kind After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep239(var P: TestPage "PGF Document Kind After"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep240(var P: TestPage "PGF Document Kind After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines2.Last());
    end;

    [TryFunction]
    local procedure TryStep241(var P: TestPage "PGF Document Kind After"; var Result: Text)
    begin
        Result := '';
        P.Lines2.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep242(var P: TestPage "PGF Document Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep243(var P: TestPage "PGF Document Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep244(var P: TestPage "PGF Document Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep245(var P: TestPage "PGF Document Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep246(var P: TestPage "PGF Document Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep247(var P: TestPage "PGF Document Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep248(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep249(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep250(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep251(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep252(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep253(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep254(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep255(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryStep256(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryStep257(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Previous());
    end;

    [TryFunction]
    local procedure TryStep258(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep259(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep260(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep261(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.New();
    end;

    [TryFunction]
    local procedure TryStep262(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.New();
    end;

    [TryFunction]
    local procedure TryStep263(var P: TestPage "PGF Document Relation Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep264(var P: TestPage "PGF Document Relation Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep265(var P: TestPage "PGF Document Relation Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep266(var P: TestPage "PGF Document Relation Link"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryStep267(var P: TestPage "PGF Document Relation Link"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep268(var P: TestPage "PGF Document Relation Quiet"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep269(var P: TestPage "PGF Document Relation Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep270(var P: TestPage "PGF Document Relation Quiet"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep271(var P: TestPage "PGF Document Relation Quiet"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep272(var P: TestPage "PGF Document Relation Quiet"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep273(var P: TestPage "PGF Document Kind First LK"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep274(var P: TestPage "PGF Document Kind First LK"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep275(var P: TestPage "PGF Document Kind First LC"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep276(var P: TestPage "PGF Document Kind First LC"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep277(var P: TestPage "PGF Document Code First LK"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep278(var P: TestPage "PGF Document Code First LK"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep279(var P: TestPage "PGF Document Code First LC"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep280(var P: TestPage "PGF Document Code First LC"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep281(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep282(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep283(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep284(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep285(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep286(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep287(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep288(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep289(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep290(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep291(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep292(var P: TestPage "PGF Card Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep293(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep294(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep295(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep296(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep297(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryStep298(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryStep299(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Previous());
    end;

    [TryFunction]
    local procedure TryStep300(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep301(var P: TestPage "PGF Card Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep302(var P: TestPage "PGF Card Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep303(var P: TestPage "PGF Card Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep304(var P: TestPage "PGF Card Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep305(var P: TestPage "PGF Card Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep306(var P: TestPage "PGF Card Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep307(var P: TestPage "PGF Card Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep308(var P: TestPage "PGF Card Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep309(var P: TestPage "PGF Card Two Boxes"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep310(var P: TestPage "PGF Card Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep311(var P: TestPage "PGF Card Two Boxes"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep312(var P: TestPage "PGF Card Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep313(var P: TestPage "PGF Card Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep314(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep315(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep316(var P: TestPage "PGF Card Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep317(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep318(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep319(var P: TestPage "PGF Card Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep320(var P: TestPage "PGF Card Lines Relation"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep321(var P: TestPage "PGF Card Lines Relation"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep322(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep323(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep324(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep325(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep326(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep327(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep328(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := P.Quiet.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep329(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryStep330(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P."Code".Editable());
    end;

    [TryFunction]
    local procedure TryStep331(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Kind.Editable());
    end;

    [TryFunction]
    local procedure TryStep332(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep333(var P: TestPage "PGF Document Quiet And Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep334(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep335(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep336(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep337(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep338(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryStep339(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryStep340(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Previous());
    end;

    [TryFunction]
    local procedure TryStep341(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryStep342(var P: TestPage "PGF Document Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryStep343(var P: TestPage "PGF Document Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep344(var P: TestPage "PGF Document Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep345(var P: TestPage "PGF Document Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep346(var P: TestPage "PGF Document Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep347(var P: TestPage "PGF Document Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep348(var P: TestPage "PGF Document Quiet Card Box"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep349(var P: TestPage "PGF Document Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep350(var P: TestPage "PGF Document Two Boxes"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep351(var P: TestPage "PGF Document Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep352(var P: TestPage "PGF Document Two Boxes"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryStep353(var P: TestPage "PGF Document Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryStep354(var P: TestPage "PGF Document Two Boxes"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep355(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep356(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep357(var P: TestPage "PGF Document Unlinked Before"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep358(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep359(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        P.RefreshPage.Invoke();
    end;

    [TryFunction]
    local procedure TryStep360(var P: TestPage "PGF Document Unlinked After"; var Result: Text)
    begin
        Result := '';
        Result := QuietStored();
    end;

    [TryFunction]
    local procedure TryStep361(var P: TestPage "PGF Document Lines Relation"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep362(var P: TestPage "PGF Document Lines Relation"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [Test]
    procedure Card_LinkField_RefusedAgainTwice()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('last#2', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        ObserveStep('write-k8', TryStep5(P, Result), Result);
        ObserveStep('last#3', TryStep2(P, Result), Result);
        ObserveStep('type#2', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('write-k8', 'ok ');
        Observer.Expect('log-write-k8', 'V(K8) NEW(K8 0) AGCR(K8 0)');
        Observer.Expect('last#3', 'ok No');
        Observer.Expect('log-last#3', '');
        Observer.Expect('type#2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type#2|code', 'TestRowNotFound');
        Observer.Expect('log-type#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K8;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_RefusedAgain_Refresh()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('refresh', TryStep6(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_RefusedAgain_BackToFirst()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('write-k1', TryStep7(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('write-k1', 'ok ');
        Observer.Expect('log-write-k1', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedValue()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(K9) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedValue_WithoutLast()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedValue_Refresh()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('refresh', TryStep6(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(K9) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedValue_Moves()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('first', TryStep8(P, Result), Result);
        ObserveStep('next', TryStep9(P, Result), Result);
        ObserveStep('new', TryStep10(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('new', 'ok ');
        Observer.Expect('log-new', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:20000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedThenRefused()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('write-k1', TryStep7(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('write-k1|text', 'Validation error for Field: ,  Message = ''The link value K1 is refused.''');
        Observer.Expect('write-k1|code', 'TestValidation');
        Observer.Expect('log-write-k1', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedValue_HostEditable()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('note-editable', TryStep11(P, Result), Result);
        ObserveStep('code-editable', TryStep12(P, Result), Result);
        ObserveStep('kind-editable', TryStep13(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('note-editable-2', TryStep11(P, Result), Result);
        ObserveStep('code-editable-2', TryStep12(P, Result), Result);
        ObserveStep('kind-editable-2', TryStep13(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('note-editable', 'ok No');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok No');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok No');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('note-editable-2', 'ok Yes');
        Observer.Expect('log-note-editable-2', '');
        Observer.Expect('code-editable-2', 'ok Yes');
        Observer.Expect('log-code-editable-2', '');
        Observer.Expect('kind-editable-2', 'ok Yes');
        Observer.Expect('log-kind-editable-2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_SameValue()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k1', TryStep7(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k1', 'ok ');
        Observer.Expect('log-write-k1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_BlankValue()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-blank', TryStep14(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-blank', 'ok ');
        Observer.Expect('log-write-blank', 'V() NEW( 0) AGCR( 0) V() NEW( 0) AGCR( 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_ValueWithLine()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'L');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('value', TryStep15(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'AGCR(K9 10000)');
        Observer.Expect('last', 'ok Yes');
        Observer.Expect('log-last', 'V(K9) AGCR(K9 10000)');
        Observer.Expect('value', 'ok stored');
        Observer.Expect('log-value', '');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_RefreshOnly()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('refresh', TryStep6(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_ChangedByAction_Refused()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('change-kind', TryStep16(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('change-kind', 'ok ');
        Observer.Expect('log-change-kind', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_ChangedByAction_Accepted()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('change-kind', TryStep16(P, Result), Result);
        ObserveStep('last', TryStep2(P, Result), Result);
        ObserveStep('type', TryStep4(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('change-kind', 'ok ');
        Observer.Expect('log-change-kind', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SecondLinkField_OtherValue()
    var
        P: TestPage "PGF Card Second Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep17(P, Result), Result);
        ObserveStep('last', TryStep18(P, Result), Result);
        ObserveStep('write-k2', TryStep19(P, Result), Result);
        ObserveStep('last#2', TryStep18(P, Result), Result);
        ObserveStep('type', TryStep20(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('write-k2', 'ok ');
        Observer.Expect('log-write-k2', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SecondLinkField_SameValue()
    var
        P: TestPage "PGF Card Second Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep17(P, Result), Result);
        ObserveStep('write-k1', TryStep21(P, Result), Result);
        ObserveStep('last', TryStep18(P, Result), Result);
        ObserveStep('type', TryStep20(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-k1', 'ok ');
        Observer.Expect('log-write-k1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_ConstLink_Refresh()
    var
        P: TestPage "PGF Card Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep22(P, Result), Result);
        ObserveStep('refresh', TryStep23(P, Result), Result);
        ObserveStep('last', TryStep24(P, Result), Result);
        ObserveStep('type', TryStep25(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_ConstLink_WriteHost()
    var
        P: TestPage "PGF Card Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep22(P, Result), Result);
        ObserveStep('write-note', TryStep26(P, Result), Result);
        ObserveStep('last', TryStep24(P, Result), Result);
        ObserveStep('type', TryStep25(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoteChangedByAction_Update()
    var
        P: TestPage "PGF Card Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep22(P, Result), Result);
        ObserveStep('change-note', TryStep27(P, Result), Result);
        ObserveStep('note', TryStep28(P, Result), Result);
        ObserveStep('last', TryStep24(P, Result), Result);
        ObserveStep('type', TryStep25(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('change-note', 'ok ');
        Observer.Expect('log-change-note', '');
        Observer.Expect('note', 'ok note 1');
        Observer.Expect('log-note', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoteChangedByAction_Save()
    var
        P: TestPage "PGF Card Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep22(P, Result), Result);
        ObserveStep('save-note', TryStep29(P, Result), Result);
        ObserveStep('note', TryStep28(P, Result), Result);
        ObserveStep('last', TryStep24(P, Result), Result);
        ObserveStep('type', TryStep25(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('save-note', 'ok ');
        Observer.Expect('log-save-note', '');
        Observer.Expect('note', 'ok note 1');
        Observer.Expect('log-note', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_RefusedAgain_PartAfter()
    var
        P: TestPage "PGF Card Kind Quiet";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep30(P, Result), Result);
        ObserveStep('write-k9', TryStep31(P, Result), Result);
        ObserveStep('last', TryStep32(P, Result), Result);
        ObserveStep('type', TryStep33(P, Result), Result);
        ObserveStep('quiet-last', TryStep34(P, Result), Result);
        ObserveStep('quiet-type', TryStep35(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'Q.NEW(H1 0) Q.AGCR(H1 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedValue_PartAfter()
    var
        P: TestPage "PGF Card Kind Quiet";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep30(P, Result), Result);
        ObserveStep('write-k9', TryStep31(P, Result), Result);
        ObserveStep('quiet-last', TryStep34(P, Result), Result);
        ObserveStep('quiet-type', TryStep35(P, Result), Result);
        ObserveStep('last', TryStep32(P, Result), Result);
        ObserveStep('type', TryStep33(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'Q.NEW(H1 0) Q.AGCR(H1 0) V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(K9) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostEditable()
    var
        P: TestPage "PGF Card Lines Only";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep36(P, Result), Result);
        ObserveStep('note-editable', TryStep37(P, Result), Result);
        ObserveStep('code-editable', TryStep38(P, Result), Result);
        ObserveStep('kind-editable', TryStep39(P, Result), Result);
        ObserveStep('last', TryStep40(P, Result), Result);
        ObserveStep('write-note', TryStep41(P, Result), Result);
        ObserveStep('note-editable-2', TryStep37(P, Result), Result);
        ObserveStep('code-editable-2', TryStep38(P, Result), Result);
        ObserveStep('kind-editable-2', TryStep39(P, Result), Result);
        ObserveStep('refresh', TryStep42(P, Result), Result);
        ObserveStep('note-editable-3', TryStep37(P, Result), Result);
        ObserveStep('code-editable-3', TryStep38(P, Result), Result);
        ObserveStep('kind-editable-3', TryStep39(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok No');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok No');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok No');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('note-editable-2', 'ok No');
        Observer.Expect('log-note-editable-2', '');
        Observer.Expect('code-editable-2', 'ok No');
        Observer.Expect('log-code-editable-2', '');
        Observer.Expect('kind-editable-2', 'ok No');
        Observer.Expect('log-kind-editable-2', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('note-editable-3', 'ok No');
        Observer.Expect('log-note-editable-3', '');
        Observer.Expect('code-editable-3', 'ok No');
        Observer.Expect('log-code-editable-3', '');
        Observer.Expect('kind-editable-3', 'ok No');
        Observer.Expect('log-kind-editable-3', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Empty()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('last', TryStep44(P, Result), Result);
        ObserveStep('type', TryStep45(P, Result), Result);
        ObserveStep('quiet-value', TryStep46(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        ObserveStep('quiet-first', TryStep48(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        ObserveStep('quiet-editable', TryStep50(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Rows()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('last', TryStep44(P, Result), Result);
        ObserveStep('type', TryStep45(P, Result), Result);
        ObserveStep('quiet-value', TryStep46(P, Result), Result);
        ObserveStep('quiet-first', TryStep48(P, Result), Result);
        ObserveStep('quiet-next', TryStep51(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        ObserveStep('quiet-editable', TryStep50(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Rows_PastEnd()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        ObserveStep('quiet-next', TryStep51(P, Result), Result);
        ObserveStep('quiet-value', TryStep46(P, Result), Result);
        ObserveStep('quiet-previous', TryStep52(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-next', 'ok No');
        Observer.Expect('log-quiet-next', '');
        Observer.Expect('quiet-value', 'ok quiet 2');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-previous', 'ok Yes');
        Observer.Expect('log-quiet-previous', 'Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Empty_HostSteps()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('write-note', TryStep53(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        ObserveStep('refresh', TryStep54(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep47(P, Result), Result);
        ObserveStep('last', TryStep44(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok No');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Empty_New()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('quiet-new', TryStep55(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Rows_HostSteps()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('write-note', TryStep53(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        ObserveStep('refresh', TryStep54(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep47(P, Result), Result);
        ObserveStep('last', TryStep44(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok Yes');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Rows_New()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('quiet-new', TryStep55(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_NoError()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Empty()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('last', TryStep57(P, Result), Result);
        ObserveStep('type', TryStep58(P, Result), Result);
        ObserveStep('quiet-value', TryStep59(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        ObserveStep('quiet-first', TryStep61(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        ObserveStep('quiet-editable', TryStep63(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Rows()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('last', TryStep57(P, Result), Result);
        ObserveStep('type', TryStep58(P, Result), Result);
        ObserveStep('quiet-value', TryStep59(P, Result), Result);
        ObserveStep('quiet-first', TryStep61(P, Result), Result);
        ObserveStep('quiet-next', TryStep64(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        ObserveStep('quiet-editable', TryStep63(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Rows_PastEnd()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        ObserveStep('quiet-next', TryStep64(P, Result), Result);
        ObserveStep('quiet-value', TryStep59(P, Result), Result);
        ObserveStep('quiet-previous', TryStep65(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-next', 'ok No');
        Observer.Expect('log-quiet-next', '');
        Observer.Expect('quiet-value', 'ok quiet 2');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-previous', 'ok Yes');
        Observer.Expect('log-quiet-previous', 'Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Empty_HostSteps()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('write-note', TryStep66(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        ObserveStep('refresh', TryStep67(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep60(P, Result), Result);
        ObserveStep('last', TryStep57(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok No');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Empty_New()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('quiet-new', TryStep68(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Rows_HostSteps()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('write-note', TryStep66(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        ObserveStep('refresh', TryStep67(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep60(P, Result), Result);
        ObserveStep('last', TryStep57(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok Yes');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Rows_New()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('quiet-new', TryStep68(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_NoError()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartBefore_Empty()
    var
        P: TestPage "PGF Card Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep69(P, Result), Result);
        ObserveStep('last', TryStep70(P, Result), Result);
        ObserveStep('type', TryStep71(P, Result), Result);
        ObserveStep('quiet-value', TryStep72(P, Result), Result);
        ObserveStep('quiet-last', TryStep73(P, Result), Result);
        ObserveStep('quiet-first', TryStep74(P, Result), Result);
        ObserveStep('quiet-type', TryStep75(P, Result), Result);
        ObserveStep('quiet-editable', TryStep76(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartBefore_Rows()
    var
        P: TestPage "PGF Card Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep69(P, Result), Result);
        ObserveStep('last', TryStep70(P, Result), Result);
        ObserveStep('type', TryStep71(P, Result), Result);
        ObserveStep('quiet-value', TryStep72(P, Result), Result);
        ObserveStep('quiet-first', TryStep74(P, Result), Result);
        ObserveStep('quiet-next', TryStep77(P, Result), Result);
        ObserveStep('quiet-last', TryStep73(P, Result), Result);
        ObserveStep('quiet-editable', TryStep76(P, Result), Result);
        ObserveStep('quiet-type', TryStep75(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartAfter_Empty()
    var
        P: TestPage "PGF Card Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep78(P, Result), Result);
        ObserveStep('last', TryStep79(P, Result), Result);
        ObserveStep('type', TryStep80(P, Result), Result);
        ObserveStep('quiet-value', TryStep81(P, Result), Result);
        ObserveStep('quiet-last', TryStep82(P, Result), Result);
        ObserveStep('quiet-first', TryStep83(P, Result), Result);
        ObserveStep('quiet-type', TryStep84(P, Result), Result);
        ObserveStep('quiet-editable', TryStep85(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartAfter_Rows()
    var
        P: TestPage "PGF Card Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep78(P, Result), Result);
        ObserveStep('last', TryStep79(P, Result), Result);
        ObserveStep('type', TryStep80(P, Result), Result);
        ObserveStep('quiet-value', TryStep81(P, Result), Result);
        ObserveStep('quiet-first', TryStep83(P, Result), Result);
        ObserveStep('quiet-next', TryStep86(P, Result), Result);
        ObserveStep('quiet-last', TryStep82(P, Result), Result);
        ObserveStep('quiet-editable', TryStep85(P, Result), Result);
        ObserveStep('quiet-type', TryStep84(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FourPartsBeside()
    var
        P: TestPage "PGF Card Four Parts";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep87(P, Result), Result);
        ObserveStep('last', TryStep88(P, Result), Result);
        ObserveStep('type', TryStep89(P, Result), Result);
        ObserveStep('quiet-last', TryStep90(P, Result), Result);
        ObserveStep('quiet3-last', TryStep91(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet3-last', 'ok No');
        Observer.Expect('log-quiet3-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_BothFail()
    var
        P: TestPage "PGF Card Both Fail";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep92(P, Result), Result);
        ObserveStep('last', TryStep93(P, Result), Result);
        ObserveStep('type', TryStep94(P, Result), Result);
        ObserveStep('last2', TryStep95(P, Result), Result);
        ObserveStep('type2', TryStep96(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last2', 'ok No');
        Observer.Expect('log-last2', '');
        Observer.Expect('type2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type2|code', 'TestRowNotFound');
        Observer.Expect('log-type2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OtherPartAccepted_After()
    var
        P: TestPage "PGF Card Kind After";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep97(P, Result), Result);
        ObserveStep('last', TryStep98(P, Result), Result);
        ObserveStep('type', TryStep99(P, Result), Result);
        ObserveStep('last2', TryStep100(P, Result), Result);
        ObserveStep('type2', TryStep101(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) V(K1) NEW(K1 0) AGCR(K1 0) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last2', 'ok No');
        Observer.Expect('log-last2', '');
        Observer.Expect('type2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type2|code', 'TestRowNotFound');
        Observer.Expect('log-type2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OtherPartFails_After()
    var
        P: TestPage "PGF Card Kind After";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep97(P, Result), Result);
        ObserveStep('last', TryStep98(P, Result), Result);
        ObserveStep('type', TryStep99(P, Result), Result);
        ObserveStep('last2', TryStep100(P, Result), Result);
        ObserveStep('type2', TryStep101(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last2', 'ok No');
        Observer.Expect('log-last2', '');
        Observer.Expect('type2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type2|code', 'TestRowNotFound');
        Observer.Expect('log-type2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactboxBeside_Empty()
    var
        P: TestPage "PGF Card Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep102(P, Result), Result);
        ObserveStep('last', TryStep103(P, Result), Result);
        ObserveStep('type', TryStep104(P, Result), Result);
        ObserveStep('quiet-last', TryStep105(P, Result), Result);
        ObserveStep('quiet-type', TryStep106(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactboxBeside_Rows()
    var
        P: TestPage "PGF Card Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep102(P, Result), Result);
        ObserveStep('last', TryStep103(P, Result), Result);
        ObserveStep('type', TryStep104(P, Result), Result);
        ObserveStep('quiet-value', TryStep107(P, Result), Result);
        ObserveStep('quiet-last', TryStep105(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        ObserveStep('refresh', TryStep111(P, Result), Result);
        ObserveStep('last#2', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        ObserveStep('refresh', TryStep111(P, Result), Result);
        ObserveStep('last#2', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_HostEditable()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('note-editable', TryStep112(P, Result), Result);
        ObserveStep('code-editable', TryStep113(P, Result), Result);
        ObserveStep('kind-editable', TryStep114(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok Yes');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok Yes');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok Yes');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_Moves()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('first', TryStep115(P, Result), Result);
        ObserveStep('next', TryStep116(P, Result), Result);
        ObserveStep('previous', TryStep117(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_Read()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('value', TryStep118(P, Result), Result);
        ObserveStep('editable', TryStep119(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_HostSteps()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('write-note', TryStep120(P, Result), Result);
        ObserveStep('host-new', TryStep121(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('host-new', 'ok ');
        Observer.Expect('log-host-new', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_Moves()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('first', TryStep115(P, Result), Result);
        ObserveStep('next', TryStep116(P, Result), Result);
        ObserveStep('previous', TryStep117(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_New()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('new', TryStep122(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('new', 'ok ');
        Observer.Expect('log-new', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_Read()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('value', TryStep118(P, Result), Result);
        ObserveStep('editable', TryStep119(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_HostSteps()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('write-note', TryStep120(P, Result), Result);
        ObserveStep('host-new', TryStep121(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('host-new', 'ok ');
        Observer.Expect('log-host-new', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationMissing()
    var
        P: TestPage "PGF Card Relation Link";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep123(P, Result), Result);
        ObserveStep('last', TryStep124(P, Result), Result);
        ObserveStep('type', TryStep125(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last|text', 'The TestPage is not open.');
        Observer.Expect('last|code', 'TestPageNotOpened');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The TestPage is not open.');
        Observer.Expect('type|code', 'TestPageNotOpened');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationFound()
    var
        P: TestPage "PGF Card Relation Link";
        Result: Text;
    begin
        Initialize();
        Seed('', 'R');
        ObserveStep('open', TryStep123(P, Result), Result);
        ObserveStep('last', TryStep124(P, Result), Result);
        ObserveStep('type', TryStep125(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;RH1:10000:typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationMissing_HostSteps()
    var
        P: TestPage "PGF Card Relation Link";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep123(P, Result), Result);
        ObserveStep('write-note', TryStep126(P, Result), Result);
        ObserveStep('refresh', TryStep127(P, Result), Result);
        ObserveStep('last', TryStep124(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note|text', 'The TestPage is not open.');
        Observer.Expect('write-note|code', 'TestPageNotOpened');
        Observer.Expect('log-write-note', '');
        Observer.Expect('refresh|text', 'The TestPage is not open.');
        Observer.Expect('refresh|code', 'TestPageNotOpened');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last|text', 'The TestPage is not open.');
        Observer.Expect('last|code', 'TestPageNotOpened');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationMissing_PartAfter()
    var
        P: TestPage "PGF Card Relation Quiet";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep128(P, Result), Result);
        ObserveStep('last', TryStep129(P, Result), Result);
        ObserveStep('type', TryStep130(P, Result), Result);
        ObserveStep('quiet-last', TryStep131(P, Result), Result);
        ObserveStep('quiet-type', TryStep132(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last|text', 'The TestPage is not open.');
        Observer.Expect('last|code', 'TestPageNotOpened');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The TestPage is not open.');
        Observer.Expect('type|code', 'TestPageNotOpened');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last|text', 'The TestPage is not open.');
        Observer.Expect('quiet-last|code', 'TestPageNotOpened');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The TestPage is not open.');
        Observer.Expect('quiet-type|code', 'TestPageNotOpened');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_KindFirstInKey_KindLinkFirst_KindRefused()
    var
        P: TestPage "PGF Card Kind First LK";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep133(P, Result), Result);
        ObserveStep('last', TryStep134(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_KindFirstInKey_KindLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Card Kind First LK";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep133(P, Result), Result);
        ObserveStep('last', TryStep134(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_KindFirstInKey_CodeLinkFirst_KindRefused()
    var
        P: TestPage "PGF Card Kind First LC";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep135(P, Result), Result);
        ObserveStep('last', TryStep136(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_KindFirstInKey_CodeLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Card Kind First LC";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep135(P, Result), Result);
        ObserveStep('last', TryStep136(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CodeFirstInKey_KindLinkFirst_KindRefused()
    var
        P: TestPage "PGF Card Code First LK";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep137(P, Result), Result);
        ObserveStep('last', TryStep138(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CodeFirstInKey_KindLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Card Code First LK";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep137(P, Result), Result);
        ObserveStep('last', TryStep138(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CodeFirstInKey_CodeLinkFirst_KindRefused()
    var
        P: TestPage "PGF Card Code First LC";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep139(P, Result), Result);
        ObserveStep('last', TryStep140(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CodeFirstInKey_CodeLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Card Code First LC";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep139(P, Result), Result);
        ObserveStep('last', TryStep140(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_RefusedAgainTwice()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('last#2', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        ObserveStep('write-k8', TryStep145(P, Result), Result);
        ObserveStep('last#3', TryStep142(P, Result), Result);
        ObserveStep('type#2', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('write-k8', 'ok ');
        Observer.Expect('log-write-k8', 'V(K8) NEW(K8 0) AGCR(K8 0)');
        Observer.Expect('last#3', 'ok No');
        Observer.Expect('log-last#3', '');
        Observer.Expect('type#2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type#2|code', 'TestRowNotFound');
        Observer.Expect('log-type#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K8;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_RefusedAgain_Refresh()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('refresh', TryStep146(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_RefusedAgain_BackToFirst()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('write-k1', TryStep147(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('write-k1', 'ok ');
        Observer.Expect('log-write-k1', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedValue()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(K9) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedValue_WithoutLast()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedValue_Refresh()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('refresh', TryStep146(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(K9) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedValue_Moves()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('first', TryStep148(P, Result), Result);
        ObserveStep('next', TryStep149(P, Result), Result);
        ObserveStep('new', TryStep150(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('new', 'ok ');
        Observer.Expect('log-new', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:20000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedThenRefused()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('write-k1', TryStep147(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('write-k1|text', 'Validation error for Field: ,  Message = ''The link value K1 is refused.''');
        Observer.Expect('write-k1|code', 'TestValidation');
        Observer.Expect('log-write-k1', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedValue_HostEditable()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('note-editable', TryStep151(P, Result), Result);
        ObserveStep('code-editable', TryStep152(P, Result), Result);
        ObserveStep('kind-editable', TryStep153(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('note-editable-2', TryStep151(P, Result), Result);
        ObserveStep('code-editable-2', TryStep152(P, Result), Result);
        ObserveStep('kind-editable-2', TryStep153(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('note-editable', 'ok No');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok No');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok No');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('note-editable-2', 'ok Yes');
        Observer.Expect('log-note-editable-2', '');
        Observer.Expect('code-editable-2', 'ok Yes');
        Observer.Expect('log-code-editable-2', '');
        Observer.Expect('kind-editable-2', 'ok Yes');
        Observer.Expect('log-kind-editable-2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_SameValue()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k1', TryStep147(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k1', 'ok ');
        Observer.Expect('log-write-k1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_BlankValue()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-blank', TryStep154(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-blank', 'ok ');
        Observer.Expect('log-write-blank', 'V() NEW( 0) AGCR( 0) V() NEW( 0) AGCR( 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_ValueWithLine()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'L');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('value', TryStep155(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'AGCR(K9 10000)');
        Observer.Expect('last', 'ok Yes');
        Observer.Expect('log-last', 'V(K9) AGCR(K9 10000)');
        Observer.Expect('value', 'ok stored');
        Observer.Expect('log-value', '');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_RefreshOnly()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('refresh', TryStep146(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_ChangedByAction_Refused()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('change-kind', TryStep156(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('change-kind', 'ok ');
        Observer.Expect('log-change-kind', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_ChangedByAction_Accepted()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('change-kind', TryStep156(P, Result), Result);
        ObserveStep('last', TryStep142(P, Result), Result);
        ObserveStep('type', TryStep144(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('change-kind', 'ok ');
        Observer.Expect('log-change-kind', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_SecondLinkField_OtherValue()
    var
        P: TestPage "PGF Document Second Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep157(P, Result), Result);
        ObserveStep('last', TryStep158(P, Result), Result);
        ObserveStep('write-k2', TryStep159(P, Result), Result);
        ObserveStep('last#2', TryStep158(P, Result), Result);
        ObserveStep('type', TryStep160(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('write-k2', 'ok ');
        Observer.Expect('log-write-k2', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_SecondLinkField_SameValue()
    var
        P: TestPage "PGF Document Second Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep157(P, Result), Result);
        ObserveStep('write-k1', TryStep161(P, Result), Result);
        ObserveStep('last', TryStep158(P, Result), Result);
        ObserveStep('type', TryStep160(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-k1', 'ok ');
        Observer.Expect('log-write-k1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_ConstLink_Refresh()
    var
        P: TestPage "PGF Document Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep162(P, Result), Result);
        ObserveStep('refresh', TryStep163(P, Result), Result);
        ObserveStep('last', TryStep164(P, Result), Result);
        ObserveStep('type', TryStep165(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_ConstLink_WriteHost()
    var
        P: TestPage "PGF Document Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep162(P, Result), Result);
        ObserveStep('write-note', TryStep166(P, Result), Result);
        ObserveStep('last', TryStep164(P, Result), Result);
        ObserveStep('type', TryStep165(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoteChangedByAction_Update()
    var
        P: TestPage "PGF Document Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep162(P, Result), Result);
        ObserveStep('change-note', TryStep167(P, Result), Result);
        ObserveStep('note', TryStep168(P, Result), Result);
        ObserveStep('last', TryStep164(P, Result), Result);
        ObserveStep('type', TryStep165(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('change-note', 'ok ');
        Observer.Expect('log-change-note', '');
        Observer.Expect('note', 'ok note 1');
        Observer.Expect('log-note', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoteChangedByAction_Save()
    var
        P: TestPage "PGF Document Const Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep162(P, Result), Result);
        ObserveStep('save-note', TryStep169(P, Result), Result);
        ObserveStep('note', TryStep168(P, Result), Result);
        ObserveStep('last', TryStep164(P, Result), Result);
        ObserveStep('type', TryStep165(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('save-note', 'ok ');
        Observer.Expect('log-save-note', '');
        Observer.Expect('note', 'ok note 1');
        Observer.Expect('log-note', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_RefusedAgain_PartAfter()
    var
        P: TestPage "PGF Document Kind Quiet";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep170(P, Result), Result);
        ObserveStep('write-k9', TryStep171(P, Result), Result);
        ObserveStep('last', TryStep172(P, Result), Result);
        ObserveStep('type', TryStep173(P, Result), Result);
        ObserveStep('quiet-last', TryStep174(P, Result), Result);
        ObserveStep('quiet-type', TryStep175(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'Q.NEW(H1 0) Q.AGCR(H1 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedValue_PartAfter()
    var
        P: TestPage "PGF Document Kind Quiet";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep170(P, Result), Result);
        ObserveStep('write-k9', TryStep171(P, Result), Result);
        ObserveStep('quiet-last', TryStep174(P, Result), Result);
        ObserveStep('quiet-type', TryStep175(P, Result), Result);
        ObserveStep('last', TryStep172(P, Result), Result);
        ObserveStep('type', TryStep173(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'Q.NEW(H1 0) Q.AGCR(H1 0) V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(K9) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;LK9:10000:typed:;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostEditable()
    var
        P: TestPage "PGF Document Lines Only";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep176(P, Result), Result);
        ObserveStep('note-editable', TryStep177(P, Result), Result);
        ObserveStep('code-editable', TryStep178(P, Result), Result);
        ObserveStep('kind-editable', TryStep179(P, Result), Result);
        ObserveStep('last', TryStep180(P, Result), Result);
        ObserveStep('write-note', TryStep181(P, Result), Result);
        ObserveStep('note-editable-2', TryStep177(P, Result), Result);
        ObserveStep('code-editable-2', TryStep178(P, Result), Result);
        ObserveStep('kind-editable-2', TryStep179(P, Result), Result);
        ObserveStep('refresh', TryStep182(P, Result), Result);
        ObserveStep('note-editable-3', TryStep177(P, Result), Result);
        ObserveStep('code-editable-3', TryStep178(P, Result), Result);
        ObserveStep('kind-editable-3', TryStep179(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok No');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok No');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok No');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('note-editable-2', 'ok No');
        Observer.Expect('log-note-editable-2', '');
        Observer.Expect('code-editable-2', 'ok No');
        Observer.Expect('log-code-editable-2', '');
        Observer.Expect('kind-editable-2', 'ok No');
        Observer.Expect('log-kind-editable-2', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('note-editable-3', 'ok No');
        Observer.Expect('log-note-editable-3', '');
        Observer.Expect('code-editable-3', 'ok No');
        Observer.Expect('log-code-editable-3', '');
        Observer.Expect('kind-editable-3', 'ok No');
        Observer.Expect('log-kind-editable-3', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Empty()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('last', TryStep184(P, Result), Result);
        ObserveStep('type', TryStep185(P, Result), Result);
        ObserveStep('quiet-value', TryStep186(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        ObserveStep('quiet-first', TryStep188(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        ObserveStep('quiet-editable', TryStep190(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Rows()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('last', TryStep184(P, Result), Result);
        ObserveStep('type', TryStep185(P, Result), Result);
        ObserveStep('quiet-value', TryStep186(P, Result), Result);
        ObserveStep('quiet-first', TryStep188(P, Result), Result);
        ObserveStep('quiet-next', TryStep191(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        ObserveStep('quiet-editable', TryStep190(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Rows_PastEnd()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        ObserveStep('quiet-next', TryStep191(P, Result), Result);
        ObserveStep('quiet-value', TryStep186(P, Result), Result);
        ObserveStep('quiet-previous', TryStep192(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-next', 'ok No');
        Observer.Expect('log-quiet-next', '');
        Observer.Expect('quiet-value', 'ok quiet 2');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-previous', 'ok Yes');
        Observer.Expect('log-quiet-previous', 'Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Empty_HostSteps()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('write-note', TryStep193(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        ObserveStep('refresh', TryStep194(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep187(P, Result), Result);
        ObserveStep('last', TryStep184(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok No');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Empty_New()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('quiet-new', TryStep195(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Rows_HostSteps()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('write-note', TryStep193(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        ObserveStep('refresh', TryStep194(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep187(P, Result), Result);
        ObserveStep('last', TryStep184(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok Yes');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Rows_New()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('quiet-new', TryStep195(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_NoError()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Empty()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('last', TryStep197(P, Result), Result);
        ObserveStep('type', TryStep198(P, Result), Result);
        ObserveStep('quiet-value', TryStep199(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        ObserveStep('quiet-first', TryStep201(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        ObserveStep('quiet-editable', TryStep203(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Rows()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('last', TryStep197(P, Result), Result);
        ObserveStep('type', TryStep198(P, Result), Result);
        ObserveStep('quiet-value', TryStep199(P, Result), Result);
        ObserveStep('quiet-first', TryStep201(P, Result), Result);
        ObserveStep('quiet-next', TryStep204(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        ObserveStep('quiet-editable', TryStep203(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Rows_PastEnd()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        ObserveStep('quiet-next', TryStep204(P, Result), Result);
        ObserveStep('quiet-value', TryStep199(P, Result), Result);
        ObserveStep('quiet-previous', TryStep205(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-next', 'ok No');
        Observer.Expect('log-quiet-next', '');
        Observer.Expect('quiet-value', 'ok quiet 2');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-previous', 'ok Yes');
        Observer.Expect('log-quiet-previous', 'Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Empty_HostSteps()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('write-note', TryStep206(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        ObserveStep('refresh', TryStep207(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep200(P, Result), Result);
        ObserveStep('last', TryStep197(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok No');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Empty_New()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('quiet-new', TryStep208(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Rows_HostSteps()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('write-note', TryStep206(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        ObserveStep('refresh', TryStep207(P, Result), Result);
        ObserveStep('quiet-last#2', TryStep200(P, Result), Result);
        ObserveStep('last', TryStep197(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last#2', 'ok Yes');
        Observer.Expect('log-quiet-last#2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Rows_New()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('quiet-new', TryStep208(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-new|text', 'New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('quiet-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-quiet-new', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_NoError()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartBefore_Empty()
    var
        P: TestPage "PGF Document Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep209(P, Result), Result);
        ObserveStep('last', TryStep210(P, Result), Result);
        ObserveStep('type', TryStep211(P, Result), Result);
        ObserveStep('quiet-value', TryStep212(P, Result), Result);
        ObserveStep('quiet-last', TryStep213(P, Result), Result);
        ObserveStep('quiet-first', TryStep214(P, Result), Result);
        ObserveStep('quiet-type', TryStep215(P, Result), Result);
        ObserveStep('quiet-editable', TryStep216(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartBefore_Rows()
    var
        P: TestPage "PGF Document Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep209(P, Result), Result);
        ObserveStep('last', TryStep210(P, Result), Result);
        ObserveStep('type', TryStep211(P, Result), Result);
        ObserveStep('quiet-value', TryStep212(P, Result), Result);
        ObserveStep('quiet-first', TryStep214(P, Result), Result);
        ObserveStep('quiet-next', TryStep217(P, Result), Result);
        ObserveStep('quiet-last', TryStep213(P, Result), Result);
        ObserveStep('quiet-editable', TryStep216(P, Result), Result);
        ObserveStep('quiet-type', TryStep215(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartAfter_Empty()
    var
        P: TestPage "PGF Document Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep218(P, Result), Result);
        ObserveStep('last', TryStep219(P, Result), Result);
        ObserveStep('type', TryStep220(P, Result), Result);
        ObserveStep('quiet-value', TryStep221(P, Result), Result);
        ObserveStep('quiet-last', TryStep222(P, Result), Result);
        ObserveStep('quiet-first', TryStep223(P, Result), Result);
        ObserveStep('quiet-type', TryStep224(P, Result), Result);
        ObserveStep('quiet-editable', TryStep225(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok ');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-first', 'ok No');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartAfter_Rows()
    var
        P: TestPage "PGF Document Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep218(P, Result), Result);
        ObserveStep('last', TryStep219(P, Result), Result);
        ObserveStep('type', TryStep220(P, Result), Result);
        ObserveStep('quiet-value', TryStep221(P, Result), Result);
        ObserveStep('quiet-first', TryStep223(P, Result), Result);
        ObserveStep('quiet-next', TryStep226(P, Result), Result);
        ObserveStep('quiet-last', TryStep222(P, Result), Result);
        ObserveStep('quiet-editable', TryStep225(P, Result), Result);
        ObserveStep('quiet-type', TryStep224(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-first', 'ok Yes');
        Observer.Expect('log-quiet-first', '');
        Observer.Expect('quiet-next', 'ok Yes');
        Observer.Expect('log-quiet-next', 'Q.AGCR(H1 20000)');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-editable', 'ok No');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FourPartsBeside()
    var
        P: TestPage "PGF Document Four Parts";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep227(P, Result), Result);
        ObserveStep('last', TryStep228(P, Result), Result);
        ObserveStep('type', TryStep229(P, Result), Result);
        ObserveStep('quiet-last', TryStep230(P, Result), Result);
        ObserveStep('quiet3-last', TryStep231(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet3-last', 'ok No');
        Observer.Expect('log-quiet3-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_BothFail()
    var
        P: TestPage "PGF Document Both Fail";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep232(P, Result), Result);
        ObserveStep('last', TryStep233(P, Result), Result);
        ObserveStep('type', TryStep234(P, Result), Result);
        ObserveStep('last2', TryStep235(P, Result), Result);
        ObserveStep('type2', TryStep236(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last2', 'ok No');
        Observer.Expect('log-last2', '');
        Observer.Expect('type2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type2|code', 'TestRowNotFound');
        Observer.Expect('log-type2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OtherPartAccepted_After()
    var
        P: TestPage "PGF Document Kind After";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep237(P, Result), Result);
        ObserveStep('last', TryStep238(P, Result), Result);
        ObserveStep('type', TryStep239(P, Result), Result);
        ObserveStep('last2', TryStep240(P, Result), Result);
        ObserveStep('type2', TryStep241(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) V(K1) NEW(K1 0) AGCR(K1 0) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last2', 'ok No');
        Observer.Expect('log-last2', '');
        Observer.Expect('type2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type2|code', 'TestRowNotFound');
        Observer.Expect('log-type2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OtherPartFails_After()
    var
        P: TestPage "PGF Document Kind After";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep237(P, Result), Result);
        ObserveStep('last', TryStep238(P, Result), Result);
        ObserveStep('type', TryStep239(P, Result), Result);
        ObserveStep('last2', TryStep240(P, Result), Result);
        ObserveStep('type2', TryStep241(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last2', 'ok No');
        Observer.Expect('log-last2', '');
        Observer.Expect('type2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type2|code', 'TestRowNotFound');
        Observer.Expect('log-type2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactboxBeside_Empty()
    var
        P: TestPage "PGF Document Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep242(P, Result), Result);
        ObserveStep('last', TryStep243(P, Result), Result);
        ObserveStep('type', TryStep244(P, Result), Result);
        ObserveStep('quiet-last', TryStep245(P, Result), Result);
        ObserveStep('quiet-type', TryStep246(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactboxBeside_Rows()
    var
        P: TestPage "PGF Document Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep242(P, Result), Result);
        ObserveStep('last', TryStep243(P, Result), Result);
        ObserveStep('type', TryStep244(P, Result), Result);
        ObserveStep('quiet-value', TryStep247(P, Result), Result);
        ObserveStep('quiet-last', TryStep245(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        ObserveStep('refresh', TryStep251(P, Result), Result);
        ObserveStep('last#2', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        ObserveStep('refresh', TryStep251(P, Result), Result);
        ObserveStep('last#2', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_HostEditable()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('note-editable', TryStep252(P, Result), Result);
        ObserveStep('code-editable', TryStep253(P, Result), Result);
        ObserveStep('kind-editable', TryStep254(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok Yes');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok Yes');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok Yes');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_Moves()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('first', TryStep255(P, Result), Result);
        ObserveStep('next', TryStep256(P, Result), Result);
        ObserveStep('previous', TryStep257(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_Read()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('value', TryStep258(P, Result), Result);
        ObserveStep('editable', TryStep259(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_HostSteps()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('write-note', TryStep260(P, Result), Result);
        ObserveStep('host-new', TryStep261(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('host-new', 'ok ');
        Observer.Expect('log-host-new', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_Moves()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('first', TryStep255(P, Result), Result);
        ObserveStep('next', TryStep256(P, Result), Result);
        ObserveStep('previous', TryStep257(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_New()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('new', TryStep262(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('new', 'ok ');
        Observer.Expect('log-new', 'V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_Read()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('value', TryStep258(P, Result), Result);
        ObserveStep('editable', TryStep259(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_HostSteps()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('write-note', TryStep260(P, Result), Result);
        ObserveStep('host-new', TryStep261(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note', 'ok ');
        Observer.Expect('log-write-note', '');
        Observer.Expect('host-new', 'ok ');
        Observer.Expect('log-host-new', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationMissing()
    var
        P: TestPage "PGF Document Relation Link";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep263(P, Result), Result);
        ObserveStep('last', TryStep264(P, Result), Result);
        ObserveStep('type', TryStep265(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last|text', 'The TestPage is not open.');
        Observer.Expect('last|code', 'TestPageNotOpened');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The TestPage is not open.');
        Observer.Expect('type|code', 'TestPageNotOpened');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationFound()
    var
        P: TestPage "PGF Document Relation Link";
        Result: Text;
    begin
        Initialize();
        Seed('', 'R');
        ObserveStep('open', TryStep263(P, Result), Result);
        ObserveStep('last', TryStep264(P, Result), Result);
        ObserveStep('type', TryStep265(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;RH1:10000:typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationMissing_HostSteps()
    var
        P: TestPage "PGF Document Relation Link";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep263(P, Result), Result);
        ObserveStep('write-note', TryStep266(P, Result), Result);
        ObserveStep('refresh', TryStep267(P, Result), Result);
        ObserveStep('last', TryStep264(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('write-note|text', 'The TestPage is not open.');
        Observer.Expect('write-note|code', 'TestPageNotOpened');
        Observer.Expect('log-write-note', '');
        Observer.Expect('refresh|text', 'The TestPage is not open.');
        Observer.Expect('refresh|code', 'TestPageNotOpened');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last|text', 'The TestPage is not open.');
        Observer.Expect('last|code', 'TestPageNotOpened');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationMissing_PartAfter()
    var
        P: TestPage "PGF Document Relation Quiet";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep268(P, Result), Result);
        ObserveStep('last', TryStep269(P, Result), Result);
        ObserveStep('type', TryStep270(P, Result), Result);
        ObserveStep('quiet-last', TryStep271(P, Result), Result);
        ObserveStep('quiet-type', TryStep272(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last|text', 'The TestPage is not open.');
        Observer.Expect('last|code', 'TestPageNotOpened');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The TestPage is not open.');
        Observer.Expect('type|code', 'TestPageNotOpened');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last|text', 'The TestPage is not open.');
        Observer.Expect('quiet-last|code', 'TestPageNotOpened');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The TestPage is not open.');
        Observer.Expect('quiet-type|code', 'TestPageNotOpened');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_KindFirstInKey_KindLinkFirst_KindRefused()
    var
        P: TestPage "PGF Document Kind First LK";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep273(P, Result), Result);
        ObserveStep('last', TryStep274(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_KindFirstInKey_KindLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Document Kind First LK";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep273(P, Result), Result);
        ObserveStep('last', TryStep274(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_KindFirstInKey_CodeLinkFirst_KindRefused()
    var
        P: TestPage "PGF Document Kind First LC";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep275(P, Result), Result);
        ObserveStep('last', TryStep276(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_KindFirstInKey_CodeLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Document Kind First LC";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep275(P, Result), Result);
        ObserveStep('last', TryStep276(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_CodeFirstInKey_KindLinkFirst_KindRefused()
    var
        P: TestPage "PGF Document Code First LK";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep277(P, Result), Result);
        ObserveStep('last', TryStep278(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_CodeFirstInKey_KindLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Document Code First LK";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep277(P, Result), Result);
        ObserveStep('last', TryStep278(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_CodeFirstInKey_CodeLinkFirst_KindRefused()
    var
        P: TestPage "PGF Document Code First LC";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep279(P, Result), Result);
        ObserveStep('last', TryStep280(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) K(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_CodeFirstInKey_CodeLinkFirst_CodeRefused()
    var
        P: TestPage "PGF Document Code First LC";
        Result: Text;
    begin
        Initialize();
        Seed('H1', '');
        ObserveStep('open', TryStep279(P, Result), Result);
        ObserveStep('last', TryStep280(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_LinesPart_Empty()
    var
        P: TestPage "PGF Card Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep281(P, Result), Result);
        ObserveStep('last', TryStep282(P, Result), Result);
        ObserveStep('type', TryStep283(P, Result), Result);
        ObserveStep('quiet-last', TryStep284(P, Result), Result);
        ObserveStep('quiet-type', TryStep285(P, Result), Result);
        ObserveStep('refresh', TryStep286(P, Result), Result);
        ObserveStep('last#2', TryStep282(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_LinesPart_Rows()
    var
        P: TestPage "PGF Card Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep281(P, Result), Result);
        ObserveStep('last', TryStep282(P, Result), Result);
        ObserveStep('type', TryStep283(P, Result), Result);
        ObserveStep('quiet-value', TryStep287(P, Result), Result);
        ObserveStep('quiet-last', TryStep284(P, Result), Result);
        ObserveStep('quiet-type', TryStep285(P, Result), Result);
        ObserveStep('refresh', TryStep286(P, Result), Result);
        ObserveStep('last#2', TryStep282(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.AGCR(H1 20000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 20000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_LinesPart_Editable()
    var
        P: TestPage "PGF Card Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep281(P, Result), Result);
        ObserveStep('note-editable', TryStep288(P, Result), Result);
        ObserveStep('code-editable', TryStep289(P, Result), Result);
        ObserveStep('kind-editable', TryStep290(P, Result), Result);
        ObserveStep('quiet-editable', TryStep291(P, Result), Result);
        ObserveStep('editable', TryStep292(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok Yes');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok Yes');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok Yes');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('quiet-editable', 'ok Yes');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_LinesPart_Empty()
    var
        P: TestPage "PGF Card Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep281(P, Result), Result);
        ObserveStep('last', TryStep282(P, Result), Result);
        ObserveStep('type', TryStep283(P, Result), Result);
        ObserveStep('quiet-last', TryStep284(P, Result), Result);
        ObserveStep('quiet-type', TryStep285(P, Result), Result);
        ObserveStep('refresh', TryStep286(P, Result), Result);
        ObserveStep('last#2', TryStep282(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_LinesPart_Rows()
    var
        P: TestPage "PGF Card Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('', 'Q');
        ObserveStep('open', TryStep281(P, Result), Result);
        ObserveStep('last', TryStep282(P, Result), Result);
        ObserveStep('type', TryStep283(P, Result), Result);
        ObserveStep('quiet-value', TryStep287(P, Result), Result);
        ObserveStep('quiet-last', TryStep284(P, Result), Result);
        ObserveStep('quiet-type', TryStep285(P, Result), Result);
        ObserveStep('refresh', TryStep286(P, Result), Result);
        ObserveStep('last#2', TryStep282(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.AGCR(H1 20000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 20000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_LinesPart_Editable()
    var
        P: TestPage "PGF Card Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('', 'Q');
        ObserveStep('open', TryStep281(P, Result), Result);
        ObserveStep('note-editable', TryStep288(P, Result), Result);
        ObserveStep('code-editable', TryStep289(P, Result), Result);
        ObserveStep('kind-editable', TryStep290(P, Result), Result);
        ObserveStep('quiet-editable', TryStep291(P, Result), Result);
        ObserveStep('editable', TryStep292(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok Yes');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok Yes');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok Yes');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('quiet-editable', 'ok Yes');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_CardPart()
    var
        P: TestPage "PGF Card Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep293(P, Result), Result);
        ObserveStep('last', TryStep294(P, Result), Result);
        ObserveStep('type', TryStep295(P, Result), Result);
        ObserveStep('refresh', TryStep296(P, Result), Result);
        ObserveStep('last#2', TryStep294(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_CardPart_Read()
    var
        P: TestPage "PGF Card Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep293(P, Result), Result);
        ObserveStep('first', TryStep297(P, Result), Result);
        ObserveStep('next', TryStep298(P, Result), Result);
        ObserveStep('previous', TryStep299(P, Result), Result);
        ObserveStep('value', TryStep300(P, Result), Result);
        ObserveStep('editable', TryStep301(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_CardPart()
    var
        P: TestPage "PGF Card Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep293(P, Result), Result);
        ObserveStep('last', TryStep294(P, Result), Result);
        ObserveStep('type', TryStep295(P, Result), Result);
        ObserveStep('refresh', TryStep296(P, Result), Result);
        ObserveStep('last#2', TryStep294(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_CardPart_Read()
    var
        P: TestPage "PGF Card Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep293(P, Result), Result);
        ObserveStep('first', TryStep297(P, Result), Result);
        ObserveStep('next', TryStep298(P, Result), Result);
        ObserveStep('previous', TryStep299(P, Result), Result);
        ObserveStep('value', TryStep300(P, Result), Result);
        ObserveStep('editable', TryStep301(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_CardPart_LinesPart()
    var
        P: TestPage "PGF Card Quiet Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep302(P, Result), Result);
        ObserveStep('last', TryStep303(P, Result), Result);
        ObserveStep('type', TryStep304(P, Result), Result);
        ObserveStep('quiet-last', TryStep305(P, Result), Result);
        ObserveStep('quiet-type', TryStep306(P, Result), Result);
        ObserveStep('refresh', TryStep307(P, Result), Result);
        ObserveStep('last#2', TryStep303(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_CardPart_LinesPart()
    var
        P: TestPage "PGF Card Quiet Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep302(P, Result), Result);
        ObserveStep('last', TryStep303(P, Result), Result);
        ObserveStep('type', TryStep304(P, Result), Result);
        ObserveStep('quiet-last', TryStep305(P, Result), Result);
        ObserveStep('quiet-type', TryStep306(P, Result), Result);
        ObserveStep('refresh', TryStep307(P, Result), Result);
        ObserveStep('last#2', TryStep303(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_TwoParts()
    var
        P: TestPage "PGF Card Two Boxes";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep308(P, Result), Result);
        ObserveStep('last', TryStep309(P, Result), Result);
        ObserveStep('type', TryStep310(P, Result), Result);
        ObserveStep('quiet-last', TryStep311(P, Result), Result);
        ObserveStep('quiet-type', TryStep312(P, Result), Result);
        ObserveStep('refresh', TryStep313(P, Result), Result);
        ObserveStep('last#2', TryStep309(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_TwoParts()
    var
        P: TestPage "PGF Card Two Boxes";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep308(P, Result), Result);
        ObserveStep('last', TryStep309(P, Result), Result);
        ObserveStep('type', TryStep310(P, Result), Result);
        ObserveStep('quiet-last', TryStep311(P, Result), Result);
        ObserveStep('quiet-type', TryStep312(P, Result), Result);
        ObserveStep('refresh', TryStep313(P, Result), Result);
        ObserveStep('last#2', TryStep309(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Rows_TypeRefresh()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('quiet-type', TryStep49(P, Result), Result);
        ObserveStep('refresh', TryStep54(P, Result), Result);
        ObserveStep('quiet-stored', TryStep314(P, Result), Result);
        ObserveStep('quiet-value', TryStep46(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartBefore_Empty_Refresh()
    var
        P: TestPage "PGF Card Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep69(P, Result), Result);
        ObserveStep('refresh', TryStep315(P, Result), Result);
        ObserveStep('quiet-last', TryStep73(P, Result), Result);
        ObserveStep('last', TryStep70(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartBefore_Rows_Refresh()
    var
        P: TestPage "PGF Card Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep69(P, Result), Result);
        ObserveStep('refresh', TryStep315(P, Result), Result);
        ObserveStep('quiet-last', TryStep73(P, Result), Result);
        ObserveStep('last', TryStep70(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartBefore_Rows_TypeRefresh()
    var
        P: TestPage "PGF Card Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep69(P, Result), Result);
        ObserveStep('quiet-type', TryStep75(P, Result), Result);
        ObserveStep('refresh', TryStep315(P, Result), Result);
        ObserveStep('quiet-stored', TryStep316(P, Result), Result);
        ObserveStep('quiet-value', TryStep72(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Rows_TypeRefresh()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('quiet-type', TryStep62(P, Result), Result);
        ObserveStep('refresh', TryStep67(P, Result), Result);
        ObserveStep('quiet-stored', TryStep317(P, Result), Result);
        ObserveStep('quiet-value', TryStep59(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartAfter_Empty_Refresh()
    var
        P: TestPage "PGF Card Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep78(P, Result), Result);
        ObserveStep('refresh', TryStep318(P, Result), Result);
        ObserveStep('quiet-last', TryStep82(P, Result), Result);
        ObserveStep('last', TryStep79(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartAfter_Rows_Refresh()
    var
        P: TestPage "PGF Card Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep78(P, Result), Result);
        ObserveStep('refresh', TryStep318(P, Result), Result);
        ObserveStep('quiet-last', TryStep82(P, Result), Result);
        ObserveStep('last', TryStep79(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_UnlinkedPartAfter_Rows_TypeRefresh()
    var
        P: TestPage "PGF Card Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep78(P, Result), Result);
        ObserveStep('quiet-type', TryStep84(P, Result), Result);
        ObserveStep('refresh', TryStep318(P, Result), Result);
        ObserveStep('quiet-stored', TryStep319(P, Result), Result);
        ObserveStep('quiet-value', TryStep81(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationMissing_PartBefore()
    var
        P: TestPage "PGF Card Lines Relation";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep320(P, Result), Result);
        ObserveStep('last', TryStep321(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_LinesPart_Empty()
    var
        P: TestPage "PGF Document Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep322(P, Result), Result);
        ObserveStep('last', TryStep323(P, Result), Result);
        ObserveStep('type', TryStep324(P, Result), Result);
        ObserveStep('quiet-last', TryStep325(P, Result), Result);
        ObserveStep('quiet-type', TryStep326(P, Result), Result);
        ObserveStep('refresh', TryStep327(P, Result), Result);
        ObserveStep('last#2', TryStep323(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_LinesPart_Rows()
    var
        P: TestPage "PGF Document Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep322(P, Result), Result);
        ObserveStep('last', TryStep323(P, Result), Result);
        ObserveStep('type', TryStep324(P, Result), Result);
        ObserveStep('quiet-value', TryStep328(P, Result), Result);
        ObserveStep('quiet-last', TryStep325(P, Result), Result);
        ObserveStep('quiet-type', TryStep326(P, Result), Result);
        ObserveStep('refresh', TryStep327(P, Result), Result);
        ObserveStep('last#2', TryStep323(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.AGCR(H1 20000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 20000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_LinesPart_Editable()
    var
        P: TestPage "PGF Document Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep322(P, Result), Result);
        ObserveStep('note-editable', TryStep329(P, Result), Result);
        ObserveStep('code-editable', TryStep330(P, Result), Result);
        ObserveStep('kind-editable', TryStep331(P, Result), Result);
        ObserveStep('quiet-editable', TryStep332(P, Result), Result);
        ObserveStep('editable', TryStep333(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok Yes');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok Yes');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok Yes');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('quiet-editable', 'ok Yes');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_LinesPart_Empty()
    var
        P: TestPage "PGF Document Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep322(P, Result), Result);
        ObserveStep('last', TryStep323(P, Result), Result);
        ObserveStep('type', TryStep324(P, Result), Result);
        ObserveStep('quiet-last', TryStep325(P, Result), Result);
        ObserveStep('quiet-type', TryStep326(P, Result), Result);
        ObserveStep('refresh', TryStep327(P, Result), Result);
        ObserveStep('last#2', TryStep323(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_LinesPart_Rows()
    var
        P: TestPage "PGF Document Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('', 'Q');
        ObserveStep('open', TryStep322(P, Result), Result);
        ObserveStep('last', TryStep323(P, Result), Result);
        ObserveStep('type', TryStep324(P, Result), Result);
        ObserveStep('quiet-value', TryStep328(P, Result), Result);
        ObserveStep('quiet-last', TryStep325(P, Result), Result);
        ObserveStep('quiet-type', TryStep326(P, Result), Result);
        ObserveStep('refresh', TryStep327(P, Result), Result);
        ObserveStep('last#2', TryStep323(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-value', 'ok quiet 1');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.AGCR(H1 20000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 20000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_LinesPart_Editable()
    var
        P: TestPage "PGF Document Quiet And Box";
        Result: Text;
    begin
        Initialize();
        Seed('', 'Q');
        ObserveStep('open', TryStep322(P, Result), Result);
        ObserveStep('note-editable', TryStep329(P, Result), Result);
        ObserveStep('code-editable', TryStep330(P, Result), Result);
        ObserveStep('kind-editable', TryStep331(P, Result), Result);
        ObserveStep('quiet-editable', TryStep332(P, Result), Result);
        ObserveStep('editable', TryStep333(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('note-editable', 'ok Yes');
        Observer.Expect('log-note-editable', '');
        Observer.Expect('code-editable', 'ok Yes');
        Observer.Expect('log-code-editable', '');
        Observer.Expect('kind-editable', 'ok Yes');
        Observer.Expect('log-kind-editable', '');
        Observer.Expect('quiet-editable', 'ok Yes');
        Observer.Expect('log-quiet-editable', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_CardPart()
    var
        P: TestPage "PGF Document Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep334(P, Result), Result);
        ObserveStep('last', TryStep335(P, Result), Result);
        ObserveStep('type', TryStep336(P, Result), Result);
        ObserveStep('refresh', TryStep337(P, Result), Result);
        ObserveStep('last#2', TryStep335(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_CardPart_Read()
    var
        P: TestPage "PGF Document Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep334(P, Result), Result);
        ObserveStep('first', TryStep338(P, Result), Result);
        ObserveStep('next', TryStep339(P, Result), Result);
        ObserveStep('previous', TryStep340(P, Result), Result);
        ObserveStep('value', TryStep341(P, Result), Result);
        ObserveStep('editable', TryStep342(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_CardPart()
    var
        P: TestPage "PGF Document Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep334(P, Result), Result);
        ObserveStep('last', TryStep335(P, Result), Result);
        ObserveStep('type', TryStep336(P, Result), Result);
        ObserveStep('refresh', TryStep337(P, Result), Result);
        ObserveStep('last#2', TryStep335(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_CardPart_Read()
    var
        P: TestPage "PGF Document Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep334(P, Result), Result);
        ObserveStep('first', TryStep338(P, Result), Result);
        ObserveStep('next', TryStep339(P, Result), Result);
        ObserveStep('previous', TryStep340(P, Result), Result);
        ObserveStep('value', TryStep341(P, Result), Result);
        ObserveStep('editable', TryStep342(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('editable', 'ok No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_CardPart_LinesPart()
    var
        P: TestPage "PGF Document Quiet Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep343(P, Result), Result);
        ObserveStep('last', TryStep344(P, Result), Result);
        ObserveStep('type', TryStep345(P, Result), Result);
        ObserveStep('quiet-last', TryStep346(P, Result), Result);
        ObserveStep('quiet-type', TryStep347(P, Result), Result);
        ObserveStep('refresh', TryStep348(P, Result), Result);
        ObserveStep('last#2', TryStep344(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_CardPart_LinesPart()
    var
        P: TestPage "PGF Document Quiet Card Box";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep343(P, Result), Result);
        ObserveStep('last', TryStep344(P, Result), Result);
        ObserveStep('type', TryStep345(P, Result), Result);
        ObserveStep('quiet-last', TryStep346(P, Result), Result);
        ObserveStep('quiet-type', TryStep347(P, Result), Result);
        ObserveStep('refresh', TryStep348(P, Result), Result);
        ObserveStep('last#2', TryStep344(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'Q.AGCR(H1 10000) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_TwoParts()
    var
        P: TestPage "PGF Document Two Boxes";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep349(P, Result), Result);
        ObserveStep('last', TryStep350(P, Result), Result);
        ObserveStep('type', TryStep351(P, Result), Result);
        ObserveStep('quiet-last', TryStep352(P, Result), Result);
        ObserveStep('quiet-type', TryStep353(P, Result), Result);
        ObserveStep('refresh', TryStep354(P, Result), Result);
        ObserveStep('last#2', TryStep350(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_TwoParts()
    var
        P: TestPage "PGF Document Two Boxes";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep349(P, Result), Result);
        ObserveStep('last', TryStep350(P, Result), Result);
        ObserveStep('type', TryStep351(P, Result), Result);
        ObserveStep('quiet-last', TryStep352(P, Result), Result);
        ObserveStep('quiet-type', TryStep353(P, Result), Result);
        ObserveStep('refresh', TryStep354(P, Result), Result);
        ObserveStep('last#2', TryStep350(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Rows_TypeRefresh()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('quiet-type', TryStep189(P, Result), Result);
        ObserveStep('refresh', TryStep194(P, Result), Result);
        ObserveStep('quiet-stored', TryStep355(P, Result), Result);
        ObserveStep('quiet-value', TryStep186(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartBefore_Empty_Refresh()
    var
        P: TestPage "PGF Document Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep209(P, Result), Result);
        ObserveStep('refresh', TryStep356(P, Result), Result);
        ObserveStep('quiet-last', TryStep213(P, Result), Result);
        ObserveStep('last', TryStep210(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartBefore_Rows_Refresh()
    var
        P: TestPage "PGF Document Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep209(P, Result), Result);
        ObserveStep('refresh', TryStep356(P, Result), Result);
        ObserveStep('quiet-last', TryStep213(P, Result), Result);
        ObserveStep('last', TryStep210(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartBefore_Rows_TypeRefresh()
    var
        P: TestPage "PGF Document Unlinked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep209(P, Result), Result);
        ObserveStep('quiet-type', TryStep215(P, Result), Result);
        ObserveStep('refresh', TryStep356(P, Result), Result);
        ObserveStep('quiet-stored', TryStep357(P, Result), Result);
        ObserveStep('quiet-value', TryStep212(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Rows_TypeRefresh()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('quiet-type', TryStep202(P, Result), Result);
        ObserveStep('refresh', TryStep207(P, Result), Result);
        ObserveStep('quiet-stored', TryStep358(P, Result), Result);
        ObserveStep('quiet-value', TryStep199(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartAfter_Empty_Refresh()
    var
        P: TestPage "PGF Document Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep218(P, Result), Result);
        ObserveStep('refresh', TryStep359(P, Result), Result);
        ObserveStep('quiet-last', TryStep222(P, Result), Result);
        ObserveStep('last', TryStep219(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW( 0) Q.AGCR( 0) Q.NEW( 0) Q.AGCR( 0)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartAfter_Rows_Refresh()
    var
        P: TestPage "PGF Document Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep218(P, Result), Result);
        ObserveStep('refresh', TryStep359(P, Result), Result);
        ObserveStep('quiet-last', TryStep222(P, Result), Result);
        ObserveStep('last', TryStep219(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-last', 'ok Yes');
        Observer.Expect('log-quiet-last', 'Q.AGCR(H1 20000)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_UnlinkedPartAfter_Rows_TypeRefresh()
    var
        P: TestPage "PGF Document Unlinked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep218(P, Result), Result);
        ObserveStep('quiet-type', TryStep224(P, Result), Result);
        ObserveStep('refresh', TryStep359(P, Result), Result);
        ObserveStep('quiet-stored', TryStep360(P, Result), Result);
        ObserveStep('quiet-value', TryStep221(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-type', 'ok ');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('quiet-stored', 'ok q;quiet 2;');
        Observer.Expect('log-quiet-stored', '');
        Observer.Expect('quiet-value', 'ok q');
        Observer.Expect('log-quiet-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:q;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationMissing_PartBefore()
    var
        P: TestPage "PGF Document Lines Relation";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep361(P, Result), Result);
        ObserveStep('last', TryStep362(P, Result), Result);
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    local procedure HostStored() Stored: Text
    var
        HostRow: Record "PGF Host Row";
    begin
        if HostRow.FindSet() then
            repeat
                Stored += HostRow."Code" + ':' + HostRow.Note + ':' + HostRow.Kind + ';';
            until HostRow.Next() = 0;
    end;

    [TryFunction]
    local procedure TryStep363(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Next());
    end;

    [TryFunction]
    local procedure TryStep364(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Previous());
    end;

    [TryFunction]
    local procedure TryStep365(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep366(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.UpdatePart.Invoke();
    end;

    [TryFunction]
    local procedure TryStep367(var P: TestPage "PGF Card Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep368(var P: TestPage "PGF Card Linked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep369(var P: TestPage "PGF Card Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep370(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Next());
    end;

    [TryFunction]
    local procedure TryStep371(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Previous());
    end;

    [TryFunction]
    local procedure TryStep372(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep373(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        P.UpdatePart.Invoke();
    end;

    [TryFunction]
    local procedure TryStep374(var P: TestPage "PGF Document Linked Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep375(var P: TestPage "PGF Document Linked After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep376(var P: TestPage "PGF Document Quiet Factbox"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Filter.SetFilter(Descr, 'x*');
    end;

    [TryFunction]
    local procedure TryStep377(var P: TestPage "PGF Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := HostStored();
    end;

    [TryFunction]
    local procedure TryStep378(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep379(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Next());
    end;

    [TryFunction]
    local procedure TryStep380(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep381(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep382(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Previous());
    end;

    [TryFunction]
    local procedure TryStep383(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H2'));
    end;

    [TryFunction]
    local procedure TryStep384(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Last());
    end;

    [TryFunction]
    local procedure TryStep385(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.First());
    end;

    [TryFunction]
    local procedure TryStep386(var P: TestPage "PGF Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := HostStored();
    end;

    [TryFunction]
    local procedure TryStep387(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryStep388(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Next());
    end;

    [TryFunction]
    local procedure TryStep389(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryStep390(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryStep391(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Previous());
    end;

    [TryFunction]
    local procedure TryStep392(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H2'));
    end;

    [TryFunction]
    local procedure TryStep393(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Last());
    end;

    [TryFunction]
    local procedure TryStep394(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.First());
    end;

    [TryFunction]
    local procedure TryStep395(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.Filter.SetFilter("Code", 'H2');
    end;

    [TryFunction]
    local procedure TryStep396(var P: TestPage "PGF Card Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.Filter.SetFilter("Code", '');
    end;

    [TryFunction]
    local procedure TryStep397(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryStep398(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsInteger());
    end;

    [TryFunction]
    local procedure TryStep399(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsDecimal());
    end;

    [TryFunction]
    local procedure TryStep400(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsBoolean());
    end;

    [TryFunction]
    local procedure TryStep401(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsDate());
    end;

    [TryFunction]
    local procedure TryStep402(var P: TestPage "PGF Card Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsTime());
    end;

    [TryFunction]
    local procedure TryStep403(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.Filter.SetFilter("Code", 'H2');
    end;

    [TryFunction]
    local procedure TryStep404(var P: TestPage "PGF Document Kind Factbox"; var Result: Text)
    begin
        Result := '';
        P.Filter.SetFilter("Code", '');
    end;

    [TryFunction]
    local procedure TryStep405(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryStep406(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsInteger());
    end;

    [TryFunction]
    local procedure TryStep407(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsDecimal());
    end;

    [TryFunction]
    local procedure TryStep408(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsBoolean());
    end;

    [TryFunction]
    local procedure TryStep409(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsDate());
    end;

    [TryFunction]
    local procedure TryStep410(var P: TestPage "PGF Document Lines Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.AsTime());
    end;

    [Test]
    procedure Card_Factbox_Refused_HostMoves()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('next', TryStep363(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        ObserveStep('previous-row', TryStep364(P, Result), Result);
        ObserveStep('last#2', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'NEW(H2 0) AGCR(H2 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_Filter()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('filter', TryStep365(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('filter', 'ok ');
        Observer.Expect('log-filter', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_HostMoves()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('next', TryStep363(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        ObserveStep('previous-row', TryStep364(P, Result), Result);
        ObserveStep('last#2', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'NEW(H2 0) AGCR(H2 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_Filter()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('filter', TryStep365(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('filter', 'ok ');
        Observer.Expect('log-filter', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_PartUpdate()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('update-part', TryStep366(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('update-part', 'ok ');
        Observer.Expect('log-update-part', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_SecondRowRefused_HostMoves()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('H2', 'H');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('next', TryStep363(P, Result), Result);
        ObserveStep('last', TryStep109(P, Result), Result);
        ObserveStep('type', TryStep110(P, Result), Result);
        ObserveStep('previous-row', TryStep364(P, Result), Result);
        ObserveStep('last#2', TryStep109(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'NEW(H2 0) AGCR(H2 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Empty_Filter()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('quiet-filter', TryStep367(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_Rows_Filter()
    var
        P: TestPage "PGF Card Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep43(P, Result), Result);
        ObserveStep('quiet-filter', TryStep367(P, Result), Result);
        ObserveStep('quiet-last', TryStep47(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Empty_Filter()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('quiet-filter', TryStep368(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_Rows_Filter()
    var
        P: TestPage "PGF Card Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep56(P, Result), Result);
        ObserveStep('quiet-filter', TryStep368(P, Result), Result);
        ObserveStep('quiet-last', TryStep60(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactboxBeside_Empty_Filter()
    var
        P: TestPage "PGF Card Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep102(P, Result), Result);
        ObserveStep('quiet-filter', TryStep369(P, Result), Result);
        ObserveStep('quiet-last', TryStep105(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactboxBeside_Rows_Filter()
    var
        P: TestPage "PGF Card Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep102(P, Result), Result);
        ObserveStep('quiet-filter', TryStep369(P, Result), Result);
        ObserveStep('quiet-last', TryStep105(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_HostMoves()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('next', TryStep370(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        ObserveStep('previous-row', TryStep371(P, Result), Result);
        ObserveStep('last#2', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'NEW(H2 0) AGCR(H2 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_Filter()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('filter', TryStep372(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('filter', 'ok ');
        Observer.Expect('log-filter', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_HostMoves()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('next', TryStep370(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        ObserveStep('previous-row', TryStep371(P, Result), Result);
        ObserveStep('last#2', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'NEW(H2 0) AGCR(H2 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_Filter()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('filter', TryStep372(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('filter', 'ok ');
        Observer.Expect('log-filter', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_PartUpdate()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('update-part', TryStep373(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('update-part', 'ok ');
        Observer.Expect('log-update-part', 'V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_SecondRowRefused_HostMoves()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('H2', 'H');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('next', TryStep370(P, Result), Result);
        ObserveStep('last', TryStep249(P, Result), Result);
        ObserveStep('type', TryStep250(P, Result), Result);
        ObserveStep('previous-row', TryStep371(P, Result), Result);
        ObserveStep('last#2', TryStep249(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'NEW(H2 0) AGCR(H2 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Empty_Filter()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('quiet-filter', TryStep374(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_Rows_Filter()
    var
        P: TestPage "PGF Document Linked Before";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep183(P, Result), Result);
        ObserveStep('quiet-filter', TryStep374(P, Result), Result);
        ObserveStep('quiet-last', TryStep187(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Empty_Filter()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('quiet-filter', TryStep375(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_Rows_Filter()
    var
        P: TestPage "PGF Document Linked After";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep196(P, Result), Result);
        ObserveStep('quiet-filter', TryStep375(P, Result), Result);
        ObserveStep('quiet-last', TryStep200(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactboxBeside_Empty_Filter()
    var
        P: TestPage "PGF Document Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep242(P, Result), Result);
        ObserveStep('quiet-filter', TryStep376(P, Result), Result);
        ObserveStep('quiet-last', TryStep245(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactboxBeside_Rows_Filter()
    var
        P: TestPage "PGF Document Quiet Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'Q');
        ObserveStep('open', TryStep242(P, Result), Result);
        ObserveStep('quiet-filter', TryStep376(P, Result), Result);
        ObserveStep('quiet-last', TryStep245(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('quiet-filter', 'ok ');
        Observer.Expect('log-quiet-filter', 'Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;QH1:10000:quiet 1;QH1:20000:quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_RefusedAgain_HostStored()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('host-stored', TryStep377(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('host-stored', 'ok H1:note 1:K9;');
        Observer.Expect('log-host-stored', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkField_AcceptedValue_HostStored()
    var
        P: TestPage "PGF Card Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep1(P, Result), Result);
        ObserveStep('write-k9', TryStep3(P, Result), Result);
        ObserveStep('host-stored', TryStep377(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('host-stored', 'ok H1:note 1:K1;');
        Observer.Expect('log-host-stored', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_SameLinkValue_HostMoves()
    var
        P: TestPage "PGF Card Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep378(P, Result), Result);
        ObserveStep('next', TryStep379(P, Result), Result);
        ObserveStep('last', TryStep380(P, Result), Result);
        ObserveStep('type', TryStep381(P, Result), Result);
        ObserveStep('previous-row', TryStep382(P, Result), Result);
        ObserveStep('last#2', TryStep380(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_SameLinkValue_GoToKey()
    var
        P: TestPage "PGF Card Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep378(P, Result), Result);
        ObserveStep('goto-h2', TryStep383(P, Result), Result);
        ObserveStep('last', TryStep380(P, Result), Result);
        ObserveStep('host-last', TryStep384(P, Result), Result);
        ObserveStep('host-first', TryStep385(P, Result), Result);
        ObserveStep('last#2', TryStep380(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-last', 'ok Yes');
        Observer.Expect('log-host-last', '');
        Observer.Expect('host-first', 'ok Yes');
        Observer.Expect('log-host-first', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_SameLinkValue_HostMoves()
    var
        P: TestPage "PGF Card Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep378(P, Result), Result);
        ObserveStep('next', TryStep379(P, Result), Result);
        ObserveStep('last', TryStep380(P, Result), Result);
        ObserveStep('type', TryStep381(P, Result), Result);
        ObserveStep('previous-row', TryStep382(P, Result), Result);
        ObserveStep('last#2', TryStep380(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_SameLinkValue_GoToKey()
    var
        P: TestPage "PGF Card Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep378(P, Result), Result);
        ObserveStep('goto-h2', TryStep383(P, Result), Result);
        ObserveStep('last', TryStep380(P, Result), Result);
        ObserveStep('host-last', TryStep384(P, Result), Result);
        ObserveStep('host-first', TryStep385(P, Result), Result);
        ObserveStep('last#2', TryStep380(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-last', 'ok Yes');
        Observer.Expect('log-host-last', '');
        Observer.Expect('host-first', 'ok Yes');
        Observer.Expect('log-host-first', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_RefusedAgain_HostStored()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('host-stored', TryStep386(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('host-stored', 'ok H1:note 1:K9;');
        Observer.Expect('log-host-stored', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkField_AcceptedValue_HostStored()
    var
        P: TestPage "PGF Document Kind Link";
        Result: Text;
    begin
        Initialize();
        Seed('K1', '');
        ObserveStep('open', TryStep141(P, Result), Result);
        ObserveStep('write-k9', TryStep143(P, Result), Result);
        ObserveStep('host-stored', TryStep386(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('write-k9', 'ok ');
        Observer.Expect('log-write-k9', 'V(K9) NEW(K9 0) AGCR(K9 0) NEW(K9 0) AGCR(K9 0) V(K9) NEW(K9 0) AGCR(K9 0)');
        Observer.Expect('host-stored', 'ok H1:note 1:K1;');
        Observer.Expect('log-host-stored', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K9;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_SameLinkValue_HostMoves()
    var
        P: TestPage "PGF Document Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep387(P, Result), Result);
        ObserveStep('next', TryStep388(P, Result), Result);
        ObserveStep('last', TryStep389(P, Result), Result);
        ObserveStep('type', TryStep390(P, Result), Result);
        ObserveStep('previous-row', TryStep391(P, Result), Result);
        ObserveStep('last#2', TryStep389(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_SameLinkValue_GoToKey()
    var
        P: TestPage "PGF Document Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep387(P, Result), Result);
        ObserveStep('goto-h2', TryStep392(P, Result), Result);
        ObserveStep('last', TryStep389(P, Result), Result);
        ObserveStep('host-last', TryStep393(P, Result), Result);
        ObserveStep('host-first', TryStep394(P, Result), Result);
        ObserveStep('last#2', TryStep389(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-last', 'ok Yes');
        Observer.Expect('log-host-last', '');
        Observer.Expect('host-first', 'ok Yes');
        Observer.Expect('log-host-first', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_SameLinkValue_HostMoves()
    var
        P: TestPage "PGF Document Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep387(P, Result), Result);
        ObserveStep('next', TryStep388(P, Result), Result);
        ObserveStep('last', TryStep389(P, Result), Result);
        ObserveStep('type', TryStep390(P, Result), Result);
        ObserveStep('previous-row', TryStep391(P, Result), Result);
        ObserveStep('last#2', TryStep389(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('previous-row', 'ok Yes');
        Observer.Expect('log-previous-row', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_SameLinkValue_GoToKey()
    var
        P: TestPage "PGF Document Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep387(P, Result), Result);
        ObserveStep('goto-h2', TryStep392(P, Result), Result);
        ObserveStep('last', TryStep389(P, Result), Result);
        ObserveStep('host-last', TryStep393(P, Result), Result);
        ObserveStep('host-first', TryStep394(P, Result), Result);
        ObserveStep('last#2', TryStep389(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-last', 'ok Yes');
        Observer.Expect('log-host-last', '');
        Observer.Expect('host-first', 'ok Yes');
        Observer.Expect('log-host-first', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_SameLinkValue_HostFilter()
    var
        P: TestPage "PGF Card Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep378(P, Result), Result);
        ObserveStep('host-filter', TryStep395(P, Result), Result);
        ObserveStep('last', TryStep380(P, Result), Result);
        ObserveStep('host-filter#2', TryStep396(P, Result), Result);
        ObserveStep('last#2', TryStep380(P, Result), Result);
        ObserveStep('goto-h2', TryStep383(P, Result), Result);
        ObserveStep('goto-h2-again', TryStep383(P, Result), Result);
        ObserveStep('last#3', TryStep380(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('host-filter', 'ok ');
        Observer.Expect('log-host-filter', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-filter#2', 'ok ');
        Observer.Expect('log-host-filter#2', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('goto-h2-again', 'ok Yes');
        Observer.Expect('log-goto-h2-again', '');
        Observer.Expect('last#3', 'ok No');
        Observer.Expect('log-last#3', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_PartEditable()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('part-editable', TryStep397(P, Result), Result);
        ObserveStep('refresh', TryStep111(P, Result), Result);
        ObserveStep('part-editable#2', TryStep397(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable', 'ok No');
        Observer.Expect('log-part-editable', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable#2', 'ok No');
        Observer.Expect('log-part-editable#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_ReadAsInteger()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-integer', TryStep398(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-integer', 'ok 0');
        Observer.Expect('log-as-integer', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_ReadAsDecimal()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-decimal', TryStep399(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-decimal', 'ok 0');
        Observer.Expect('log-as-decimal', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_ReadAsBoolean()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-boolean', TryStep400(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-boolean', 'ok No');
        Observer.Expect('log-as-boolean', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_ReadAsDate()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-date', TryStep401(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-date', 'ok ');
        Observer.Expect('log-as-date', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Refused_ReadAsTime()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-time', TryStep402(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-time', 'ok ');
        Observer.Expect('log-as-time', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_SameLinkValue_HostFilter()
    var
        P: TestPage "PGF Card Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep378(P, Result), Result);
        ObserveStep('host-filter', TryStep395(P, Result), Result);
        ObserveStep('last', TryStep380(P, Result), Result);
        ObserveStep('host-filter#2', TryStep396(P, Result), Result);
        ObserveStep('last#2', TryStep380(P, Result), Result);
        ObserveStep('goto-h2', TryStep383(P, Result), Result);
        ObserveStep('goto-h2-again', TryStep383(P, Result), Result);
        ObserveStep('last#3', TryStep380(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('host-filter', 'ok ');
        Observer.Expect('log-host-filter', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-filter#2', 'ok ');
        Observer.Expect('log-host-filter#2', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('goto-h2-again', 'ok Yes');
        Observer.Expect('log-goto-h2-again', '');
        Observer.Expect('last#3', 'ok No');
        Observer.Expect('log-last#3', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_PartEditable()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('part-editable', TryStep397(P, Result), Result);
        ObserveStep('refresh', TryStep111(P, Result), Result);
        ObserveStep('part-editable#2', TryStep397(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable', 'ok No');
        Observer.Expect('log-part-editable', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable#2', 'ok No');
        Observer.Expect('log-part-editable#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_ReadAsInteger()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-integer', TryStep398(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-integer', 'ok 0');
        Observer.Expect('log-as-integer', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_ReadAsDecimal()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-decimal', TryStep399(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-decimal', 'ok 0');
        Observer.Expect('log-as-decimal', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_ReadAsBoolean()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-boolean', TryStep400(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-boolean', 'ok No');
        Observer.Expect('log-as-boolean', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_ReadAsDate()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-date', TryStep401(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-date', 'ok ');
        Observer.Expect('log-as-date', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_Accepted_ReadAsTime()
    var
        P: TestPage "PGF Card Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep108(P, Result), Result);
        ObserveStep('as-time', TryStep402(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-time', 'ok ');
        Observer.Expect('log-as-time', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_SameLinkValue_HostFilter()
    var
        P: TestPage "PGF Document Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', 'H');
        ObserveStep('open', TryStep387(P, Result), Result);
        ObserveStep('host-filter', TryStep403(P, Result), Result);
        ObserveStep('last', TryStep389(P, Result), Result);
        ObserveStep('host-filter#2', TryStep404(P, Result), Result);
        ObserveStep('last#2', TryStep389(P, Result), Result);
        ObserveStep('goto-h2', TryStep392(P, Result), Result);
        ObserveStep('goto-h2-again', TryStep392(P, Result), Result);
        ObserveStep('last#3', TryStep389(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('host-filter', 'ok ');
        Observer.Expect('log-host-filter', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-filter#2', 'ok ');
        Observer.Expect('log-host-filter#2', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('goto-h2-again', 'ok Yes');
        Observer.Expect('log-goto-h2-again', '');
        Observer.Expect('last#3', 'ok No');
        Observer.Expect('log-last#3', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_PartEditable()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('part-editable', TryStep405(P, Result), Result);
        ObserveStep('refresh', TryStep251(P, Result), Result);
        ObserveStep('part-editable#2', TryStep405(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable', 'ok No');
        Observer.Expect('log-part-editable', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable#2', 'ok No');
        Observer.Expect('log-part-editable#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_ReadAsInteger()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-integer', TryStep406(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-integer', 'ok 0');
        Observer.Expect('log-as-integer', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_ReadAsDecimal()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-decimal', TryStep407(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-decimal', 'ok 0');
        Observer.Expect('log-as-decimal', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_ReadAsBoolean()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-boolean', TryStep408(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-boolean', 'ok No');
        Observer.Expect('log-as-boolean', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_ReadAsDate()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-date', TryStep409(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-date', 'ok ');
        Observer.Expect('log-as-date', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Refused_ReadAsTime()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('all', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-time', TryStep410(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-time', 'ok ');
        Observer.Expect('log-as-time', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_SameLinkValue_HostFilter()
    var
        P: TestPage "PGF Document Kind Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', 'H');
        ObserveStep('open', TryStep387(P, Result), Result);
        ObserveStep('host-filter', TryStep403(P, Result), Result);
        ObserveStep('last', TryStep389(P, Result), Result);
        ObserveStep('host-filter#2', TryStep404(P, Result), Result);
        ObserveStep('last#2', TryStep389(P, Result), Result);
        ObserveStep('goto-h2', TryStep392(P, Result), Result);
        ObserveStep('goto-h2-again', TryStep392(P, Result), Result);
        ObserveStep('last#3', TryStep389(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('host-filter', 'ok ');
        Observer.Expect('log-host-filter', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-filter#2', 'ok ');
        Observer.Expect('log-host-filter#2', '');
        Observer.Expect('last#2', 'ok No');
        Observer.Expect('log-last#2', '');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', '');
        Observer.Expect('goto-h2-again', 'ok Yes');
        Observer.Expect('log-goto-h2-again', '');
        Observer.Expect('last#3', 'ok No');
        Observer.Expect('log-last#3', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;H2:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_PartEditable()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('part-editable', TryStep405(P, Result), Result);
        ObserveStep('refresh', TryStep251(P, Result), Result);
        ObserveStep('part-editable#2', TryStep405(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable', 'ok No');
        Observer.Expect('log-part-editable', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('part-editable#2', 'ok No');
        Observer.Expect('log-part-editable#2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_ReadAsInteger()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-integer', TryStep406(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-integer', 'ok 0');
        Observer.Expect('log-as-integer', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_ReadAsDecimal()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-decimal', TryStep407(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-decimal', 'ok 0');
        Observer.Expect('log-as-decimal', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_ReadAsBoolean()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-boolean', TryStep408(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-boolean', 'ok No');
        Observer.Expect('log-as-boolean', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_ReadAsDate()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-date', TryStep409(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-date', 'ok ');
        Observer.Expect('log-as-date', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_Accepted_ReadAsTime()
    var
        P: TestPage "PGF Document Lines Factbox";
        Result: Text;
    begin
        Initialize();
        Seed('', '');
        ObserveStep('open', TryStep248(P, Result), Result);
        ObserveStep('as-time', TryStep410(P, Result), Result);
        P.Close();
        ObserveEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('as-time', 'ok ');
        Observer.Expect('log-as-time', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:note 1:K1;');
        Observer.Verify();
    end;

    local procedure SeedTwoHosts(Refused: Text; QuietRows: Integer)
    var
        HostRow: Record "PGF Host Row";
        QuietRow: Record "PGF Quiet Row";
        i: Integer;
    begin
        for i := 1 to 2 do begin
            HostRow."Code" := 'H' + Format(i);
            HostRow.Note := 'n1';
            HostRow.Kind := 'K1';
            HostRow.Insert();
        end;
        for i := 1 to QuietRows do begin
            QuietRow."Head Code" := 'H1';
            QuietRow."Line No." := i * 10000;
            QuietRow.Descr := 'quiet ' + Format(i);
            QuietRow.Insert();
        end;
        LinkLog.Reset(Refused);
    end;

    local procedure AddLine(LinkValue: Code[10])
    var
        LinkRow: Record "PGF Link Row";
    begin
        LinkRow."Head Code" := LinkValue;
        LinkRow."Line No." := 10000;
        LinkRow.Descr := 'added';
        LinkRow.Insert();
    end;

    local procedure ObserveResult(StepName: Text; Result: Text)
    begin
        if Result <> '' then
            Observer.Observe(StepName, Result);
        Observer.Observe('log-' + StepName, LinkLog.Take());
    end;

    local procedure StoredRows() Result: Text
    var
        HostRow: Record "PGF Host Row";
        LinkRow: Record "PGF Link Row";
    begin
        if HostRow.FindSet() then
            repeat
                Result += HostRow."Code" + ':' + HostRow.Note + ':' + HostRow.Kind + ';';
            until HostRow.Next() = 0;
        if LinkRow.FindSet() then
            repeat
                Result += LinkRow."Head Code" + ' ' + Format(LinkRow."Line No.") + ':' + LinkRow.Descr + ';';
            until LinkRow.Next() = 0;
        Result += QuietStored();
    end;

    [Test]
    procedure Card_Factbox_PlainPart_Refused()
    // CLAIM: a FactBox part without AutoSplitKey and DelayedInsert does not validate its link value.
    var
        P: TestPage "PGF Card Plain Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_PlainPart_Accepted()
    // CLAIM: a FactBox part without AutoSplitKey and DelayedInsert does not validate its link value.
    var
        P: TestPage "PGF Card Plain Box";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationMissing_PlainPart()
    // CLAIM: a missing related row stops the open, part without AutoSplitKey and DelayedInsert.
    var
        P: TestPage "PGF Card Plain Rel";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Observe('log-open', LinkLog.Take());
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_SplitPart_Refused()
    // CLAIM: a FactBox part with AutoSplitKey only does not validate its link value.
    var
        P: TestPage "PGF Card Split Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationMissing_SplitPart()
    // CLAIM: a missing related row stops the open, part with AutoSplitKey only.
    var
        P: TestPage "PGF Card Split Rel";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Observe('log-open', LinkLog.Take());
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_DelayedPart_Refused()
    // CLAIM: a FactBox part with DelayedInsert only does not validate its link value.
    var
        P: TestPage "PGF Card Delayed Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RelationMissing_DelayedPart()
    // CLAIM: a missing related row stops the open, part with DelayedInsert only.
    var
        P: TestPage "PGF Card Delayed Rel";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Observe('log-open', LinkLog.Take());
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartBefore_TypeNextOnLastRow()
    // CLAIM: after typing into the last row of another part Next answers No: that part has no new line.
    var
        P: TestPage "PGF Card Linked Before";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        ObserveResult('value', P.Quiet.Descr.Value());
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('value', 'typed');
        Observer.Expect('log-value', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkedPartAfter_TypeNextOnLastRow()
    // CLAIM: after typing into the last row of another part Next answers No: that part has no new line.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        ObserveResult('value', P.Quiet.Descr.Value());
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('value', 'typed');
        Observer.Expect('log-value', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineInserted_NextSameLinkValue()
    // CLAIM: a line added meanwhile shows after a refresh, not as the host moves to a row with the same link value (on BC 29.0 then too).
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('move', Format(P.Next()));
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('last again', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('move', 'Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when the host moves to a row with the same link value, and shows the new line.
        Observer.Expect('log-move', 'AGCR(K1 10000) AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
#else
        Observer.Expect('log-move', '');
        Observer.Expect('last', 'No');
#endif
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('last again', 'Yes');
        Observer.Expect('log-last again', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineInserted_GoToKeySameLinkValue()
    // CLAIM: a line added meanwhile shows after a refresh, not as the host moves to a row with the same link value (on BC 29.0 then too).
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('move', Format(P.GoToKey('H2')));
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('last again', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('move', 'Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when the host moves to a row with the same link value, and shows the new line.
        Observer.Expect('log-move', 'AGCR(K1 10000) AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
#else
        Observer.Expect('log-move', '');
        Observer.Expect('last', 'No');
#endif
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('last again', 'Yes');
        Observer.Expect('log-last again', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_PlainPart_Refused()
    // CLAIM: a FactBox part without AutoSplitKey and DelayedInsert does not validate its link value.
    var
        P: TestPage "PGF Document Plain Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_PlainPart_Accepted()
    // CLAIM: a FactBox part without AutoSplitKey and DelayedInsert does not validate its link value.
    var
        P: TestPage "PGF Document Plain Box";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationMissing_PlainPart()
    // CLAIM: a missing related row stops the open, part without AutoSplitKey and DelayedInsert.
    var
        P: TestPage "PGF Document Plain Rel";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Observe('log-open', LinkLog.Take());
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_SplitPart_Refused()
    // CLAIM: a FactBox part with AutoSplitKey only does not validate its link value.
    var
        P: TestPage "PGF Document Split Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationMissing_SplitPart()
    // CLAIM: a missing related row stops the open, part with AutoSplitKey only.
    var
        P: TestPage "PGF Document Split Rel";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Observe('log-open', LinkLog.Take());
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_DelayedPart_Refused()
    // CLAIM: a FactBox part with DelayedInsert only does not validate its link value.
    var
        P: TestPage "PGF Document Delayed Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RelationMissing_DelayedPart()
    // CLAIM: a missing related row stops the open, part with DelayedInsert only.
    var
        P: TestPage "PGF Document Delayed Rel";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Observe('log-open', LinkLog.Take());
        Observer.Expect('open|text', 'The field Head Code of table PGF Relation Row contains a value (H1) that cannot be found in the related table (PGF Known Code).');
        Observer.Expect('open|code', 'TestWrapped');
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartBefore_TypeNextOnLastRow()
    // CLAIM: after typing into the last row of another part Next answers No: that part has no new line.
    var
        P: TestPage "PGF Document Linked Before";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        ObserveResult('value', P.Quiet.Descr.Value());
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'Q.AGCR(H1 10000) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('value', 'typed');
        Observer.Expect('log-value', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkedPartAfter_TypeNextOnLastRow()
    // CLAIM: after typing into the last row of another part Next answers No: that part has no new line.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        ObserveResult('value', P.Quiet.Descr.Value());
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('value', 'typed');
        Observer.Expect('log-value', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineInserted_NextSameLinkValue()
    // CLAIM: a line added meanwhile shows after a refresh, not as the host moves to a row with the same link value (on BC 29.0 then too).
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('move', Format(P.Next()));
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('last again', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('move', 'Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when the host moves to a row with the same link value, and shows the new line.
        Observer.Expect('log-move', 'AGCR(K1 10000) AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
#else
        Observer.Expect('log-move', '');
        Observer.Expect('last', 'No');
#endif
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('last again', 'Yes');
        Observer.Expect('log-last again', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineInserted_GoToKeySameLinkValue()
    // CLAIM: a line added meanwhile shows after a refresh, not as the host moves to a row with the same link value (on BC 29.0 then too).
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('move', Format(P.GoToKey('H2')));
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('last again', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('move', 'Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when the host moves to a row with the same link value, and shows the new line.
        Observer.Expect('log-move', 'AGCR(K1 10000) AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
#else
        Observer.Expect('log-move', '');
        Observer.Expect('last', 'No');
#endif
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('last again', 'Yes');
        Observer.Expect('log-last again', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_PlainPart_PlainPartAfter_Empty()
    // CLAIM: the failed part sets neither AutoSplitKey nor DelayedInsert, the other part neither: its blank line runs twice.
    var
        P: TestPage "PGF Card Plain Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Quiet.Last()));
        ObserveResult('last failed', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('last failed', 'No');
        Observer.Expect('log-last failed', '');
        Observer.Expect('log-refresh', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_PlainPart_PlainPartAfter_Rows_TypeNextOnLastRow()
    // CLAIM: the failed part sets neither AutoSplitKey nor DelayedInsert, the other part neither: that part has no new line.
    var
        P: TestPage "PGF Card Plain Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SplitPart_DelayedPartAfter_Empty()
    // CLAIM: the failed part sets AutoSplitKey only, the other part DelayedInsert only: its blank line runs twice.
    var
        P: TestPage "PGF Card Split Delayed Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Quiet.Last()));
        ObserveResult('last failed', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('last failed', 'No');
        Observer.Expect('log-last failed', '');
        Observer.Expect('log-refresh', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SplitPart_DelayedPartAfter_Rows_TypeNextOnLastRow()
    // CLAIM: the failed part sets AutoSplitKey only, the other part DelayedInsert only: that part has no new line.
    var
        P: TestPage "PGF Card Split Delayed Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_BothPart_PlainPartAfter_Empty()
    // CLAIM: the failed part sets AutoSplitKey and DelayedInsert, the other part neither: its blank line runs twice.
    var
        P: TestPage "PGF Card Both Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Quiet.Last()));
        ObserveResult('last failed', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('last failed', 'No');
        Observer.Expect('log-last failed', '');
        Observer.Expect('log-refresh', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_BothPart_PlainPartAfter_Rows_TypeNextOnLastRow()
    // CLAIM: the failed part sets AutoSplitKey and DelayedInsert, the other part neither: that part has no new line.
    var
        P: TestPage "PGF Card Both Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_PlainPart_PlainPartAfter_Empty()
    // CLAIM: the failed part sets neither AutoSplitKey nor DelayedInsert, the other part neither: its blank line runs twice.
    var
        P: TestPage "PGF Docu Plain Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Quiet.Last()));
        ObserveResult('last failed', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('last failed', 'No');
        Observer.Expect('log-last failed', '');
        Observer.Expect('log-refresh', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_PlainPart_PlainPartAfter_Rows_TypeNextOnLastRow()
    // CLAIM: the failed part sets neither AutoSplitKey nor DelayedInsert, the other part neither: that part has no new line.
    var
        P: TestPage "PGF Docu Plain Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_SplitPart_DelayedPartAfter_Empty()
    // CLAIM: the failed part sets AutoSplitKey only, the other part DelayedInsert only: its blank line runs twice.
    var
        P: TestPage "PGF Docu Split Delayed Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Quiet.Last()));
        ObserveResult('last failed', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('last failed', 'No');
        Observer.Expect('log-last failed', '');
        Observer.Expect('log-refresh', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_SplitPart_DelayedPartAfter_Rows_TypeNextOnLastRow()
    // CLAIM: the failed part sets AutoSplitKey only, the other part DelayedInsert only: that part has no new line.
    var
        P: TestPage "PGF Docu Split Delayed Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_BothPart_PlainPartAfter_Empty()
    // CLAIM: the failed part sets AutoSplitKey and DelayedInsert, the other part neither: its blank line runs twice.
    var
        P: TestPage "PGF Docu Both Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Quiet.Last()));
        ObserveResult('last failed', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('last failed', 'No');
        Observer.Expect('log-last failed', '');
        Observer.Expect('log-refresh', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_BothPart_PlainPartAfter_Rows_TypeNextOnLastRow()
    // CLAIM: the failed part sets AutoSplitKey and DelayedInsert, the other part neither: that part has no new line.
    var
        P: TestPage "PGF Docu Both Plain Pair";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('last', Format(P.Quiet.Last()));
        P.Quiet.Descr.SetValue('typed');
        ObserveResult('type', '');
        ObserveResult('next', Format(P.Quiet.Next()));
        Observer.Observe('stored-before-close', QuietStored());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000) Q.AGCR(H1 20000)');
        Observer.Expect('log-type', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('stored-before-close', 'quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_OnAfterGetCurrRecord_Update()
    // CLAIM: CurrPage.Update(false) of a FactBox part in its own OnAfterGetCurrRecord as the host opens.
    var
        P: TestPage "PGF Card AGCR Update Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_OnAfterGetCurrRecord_UpdateSave()
    // CLAIM: CurrPage.Update(true) of a FactBox part in its own OnAfterGetCurrRecord as the host opens.
    var
        P: TestPage "PGF Card AGCR UpdateSave Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_OnAfterGetCurrRecord_SaveRecord()
    // CLAIM: CurrPage.SaveRecord() of a FactBox part in its own OnAfterGetCurrRecord as the host opens.
    var
        P: TestPage "PGF Card AGCR SaveRecord Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_OnNewRecord_Update()
    // CLAIM: CurrPage.Update(false) of a FactBox part in its own OnNewRecord as the host opens.
    var
        P: TestPage "PGF Card NEW Update Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_OnNewRecord_UpdateSave()
    // CLAIM: CurrPage.Update(true) of a FactBox part in its own OnNewRecord as the host opens.
    var
        P: TestPage "PGF Card NEW UpdateSave Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 10000)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(H1 10000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;H1 10000:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_OnNewRecord_SaveRecord()
    // CLAIM: CurrPage.SaveRecord() of a FactBox part in its own OnNewRecord as the host opens.
    var
        P: TestPage "PGF Card NEW SaveRecord Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 10000)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(H1 10000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;H1 10000:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_OnAfterGetCurrRecord_Update()
    // CLAIM: CurrPage.Update(false) of a FactBox part in its own OnAfterGetCurrRecord as the host opens.
    var
        P: TestPage "PGF Docu AGCR Update Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_OnAfterGetCurrRecord_UpdateSave()
    // CLAIM: CurrPage.Update(true) of a FactBox part in its own OnAfterGetCurrRecord as the host opens.
    var
        P: TestPage "PGF Docu AGCR UpdateSave Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_OnAfterGetCurrRecord_SaveRecord()
    // CLAIM: CurrPage.SaveRecord() of a FactBox part in its own OnAfterGetCurrRecord as the host opens.
    var
        P: TestPage "PGF Docu AGCR SaveRecord Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_OnNewRecord_Update()
    // CLAIM: CurrPage.Update(false) of a FactBox part in its own OnNewRecord as the host opens.
    var
        P: TestPage "PGF Docu NEW Update Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_OnNewRecord_UpdateSave()
    // CLAIM: CurrPage.Update(true) of a FactBox part in its own OnNewRecord as the host opens.
    var
        P: TestPage "PGF Docu NEW UpdateSave Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 10000)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(H1 10000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;H1 10000:;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_OnNewRecord_SaveRecord()
    // CLAIM: CurrPage.SaveRecord() of a FactBox part in its own OnNewRecord as the host opens.
    var
        P: TestPage "PGF Docu NEW SaveRecord Box";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(H1 0) AGCR(H1 10000)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-refresh', 'AGCR(H1 10000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;H1 10000:;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkFieldOutsideKey_KeyValueRefused()
    // CLAIM: a link field outside the primary key puts no value on the blank line and validates none, whatever its field number.
    var
        P: TestPage "PGF Card Low Kind";
    begin
        Initialize();
        SeedTwoHosts('H1', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V( H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinkFieldOutsideKey_OtherValueRefused()
    // CLAIM: a link field outside the primary key puts no value on the blank line and validates none, whatever its field number.
    var
        P: TestPage "PGF Card Low Kind";
    begin
        Initialize();
        SeedTwoHosts('K1', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V( H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V( H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', 'V( H1) NEW(H1 0) AGCR(H1 0) V( H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkFieldOutsideKey_KeyValueRefused()
    // CLAIM: a link field outside the primary key puts no value on the blank line and validates none, whatever its field number.
    var
        P: TestPage "PGF Document Low Kind";
    begin
        Initialize();
        SeedTwoHosts('H1', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V( H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinkFieldOutsideKey_OtherValueRefused()
    // CLAIM: a link field outside the primary key puts no value on the blank line and validates none, whatever its field number.
    var
        P: TestPage "PGF Document Low Kind";
    begin
        Initialize();
        SeedTwoHosts('K1', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V( H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V( H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', 'V( H1) NEW(H1 0) AGCR(H1 0) V( H1) NEW(H1 0) AGCR(H1 0)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_Refresh_Moves()
    // CLAIM: a line stored while the page is open; after a refresh the part shows the line and has no new-row line: Next, Previous, Last and GoToKey read nothing.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('next', Format(P.Lines.Next()));
        ObserveResult('previous', Format(P.Lines.Previous()));
        ObserveResult('last', Format(P.Lines.Last()));
        ObserveResult('goto', Format(P.Lines.GoToKey('K1', 10000)));
        ObserveResult('editable', Format(P.Lines.Editable()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('value', 'added');
        Observer.Expect('log-value', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'No');
        Observer.Expect('log-previous', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log-goto', '');
        Observer.Expect('editable', 'No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_AcceptedValue_Refresh()
    // CLAIM: a line stored while the page is open; the same with a link value that would be accepted.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('next', Format(P.Lines.Next()));
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_RefreshTwice()
    // CLAIM: a line stored while the page is open; a second refresh reads the line again and starts no blank line.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.RefreshPage.Invoke();
        ObserveResult('refresh again', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('log-refresh again', 'AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_TwoLines_Refresh()
    // CLAIM: a line stored while the page is open; two lines: Last goes to the second and reads it once, Next past it answers No.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        AddSecondLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('last', Format(P.Lines.Last()));
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('next', Format(P.Lines.Next()));
        ObserveResult('previous', Format(P.Lines.Previous()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'AGCR(K1 20000)');
        Observer.Expect('value', 'second');
        Observer.Expect('log-value', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log-previous', 'AGCR(K1 10000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;K1 20000:second;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_GoToKeyBeforeRefresh()
    // CLAIM: a line stored while the page is open; before a refresh GoToKey does not find the line.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('goto', Format(P.Lines.GoToKey('K1', 10000)));
        ObserveResult('value', P.Lines.Descr.Value());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto', 'No');
        Observer.Expect('log-goto', '');
        Observer.Expect('log-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_PartFilter()
    // CLAIM: a line stored while the page is open; a filter on the part that the line matches shows it.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.Lines.Filter.SetFilter(Descr, 'added');
        ObserveResult('filter', '');
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-filter', 'AGCR(K1 10000)');
        Observer.Expect('value', 'added');
        Observer.Expect('log-value', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_HostAwayAndBack()
    // CLAIM: a line stored while the page is open; the line shows when the host comes back from a row with another link value.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        SetKind('H2', 'K2');
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('away', Format(P.Next()));
        ObserveResult('last there', Format(P.Lines.Last()));
        ObserveResult('back', Format(P.Previous()));
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('away', 'Yes');
        Observer.Expect('log-away', 'NEW(K2 0) AGCR(K2 0)');
        Observer.Expect('last there', 'No');
        Observer.Expect('log-last there', '');
        Observer.Expect('back', 'Yes');
        Observer.Expect('log-back', 'AGCR(K1 10000)');
        Observer.Expect('value', 'added');
        Observer.Expect('log-value', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K2;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_GoToSameRow()
    // CLAIM: a line stored while the page is open; GoToKey of the host onto the row it stands on.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('goto', Format(P.GoToKey('H1')));
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto', 'Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when the host moves, and shows the line.
        Observer.Expect('log-goto', 'AGCR(K1 10000) AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
#else
        Observer.Expect('log-goto', '');
        Observer.Expect('last', 'No');
#endif
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_Refresh_NextSameLinkValue()
    // CLAIM: a line stored while the page is open; after a refresh a host row with the same link value reads nothing, also on 29.0.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('move', Format(P.Next()));
        ObserveResult('last', Format(P.Lines.Last()));
        ObserveResult('back', Format(P.Previous()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('move', 'Yes');
        Observer.Expect('log-move', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('back', 'Yes');
        Observer.Expect('log-back', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Factbox_LineStored_Deleted_Refresh()
    // CLAIM: a line stored while the page is open; the line is deleted after a refresh showed it: the next refresh runs the blank line twice, without a validation.
    var
        P: TestPage "PGF Card Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        DeleteLines();
        ObserveResult('delete', '');
        P.RefreshPage.Invoke();
        ObserveResult('refresh again', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('log-delete', '');
        Observer.Expect('log-refresh again', 'NEW(K1 0) AGCR(K1 0) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_Refresh_Moves()
    // CLAIM: a line stored while the page is open; after a refresh the part shows the line and has no new-row line: Next, Previous, Last and GoToKey read nothing.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('next', Format(P.Lines.Next()));
        ObserveResult('previous', Format(P.Lines.Previous()));
        ObserveResult('last', Format(P.Lines.Last()));
        ObserveResult('goto', Format(P.Lines.GoToKey('K1', 10000)));
        ObserveResult('editable', Format(P.Lines.Editable()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('value', 'added');
        Observer.Expect('log-value', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'No');
        Observer.Expect('log-previous', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log-goto', '');
        Observer.Expect('editable', 'No');
        Observer.Expect('log-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_AcceptedValue_Refresh()
    // CLAIM: a line stored while the page is open; the same with a link value that would be accepted.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('next', Format(P.Lines.Next()));
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_RefreshTwice()
    // CLAIM: a line stored while the page is open; a second refresh reads the line again and starts no blank line.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        P.RefreshPage.Invoke();
        ObserveResult('refresh again', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('log-refresh again', 'AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_TwoLines_Refresh()
    // CLAIM: a line stored while the page is open; two lines: Last goes to the second and reads it once, Next past it answers No.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        AddSecondLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('last', Format(P.Lines.Last()));
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('next', Format(P.Lines.Next()));
        ObserveResult('previous', Format(P.Lines.Previous()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', 'AGCR(K1 20000)');
        Observer.Expect('value', 'second');
        Observer.Expect('log-value', '');
        Observer.Expect('next', 'No');
        Observer.Expect('log-next', '');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log-previous', 'AGCR(K1 10000)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;K1 20000:second;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_GoToKeyBeforeRefresh()
    // CLAIM: a line stored while the page is open; before a refresh GoToKey does not find the line.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('goto', Format(P.Lines.GoToKey('K1', 10000)));
        ObserveResult('value', P.Lines.Descr.Value());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto', 'No');
        Observer.Expect('log-goto', '');
        Observer.Expect('log-value', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_PartFilter()
    // CLAIM: a line stored while the page is open; a filter on the part that the line matches shows it.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.Lines.Filter.SetFilter(Descr, 'added');
        ObserveResult('filter', '');
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-filter', 'AGCR(K1 10000)');
        Observer.Expect('value', 'added');
        Observer.Expect('log-value', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_HostAwayAndBack()
    // CLAIM: a line stored while the page is open; the line shows when the host comes back from a row with another link value.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        SetKind('H2', 'K2');
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('away', Format(P.Next()));
        ObserveResult('last there', Format(P.Lines.Last()));
        ObserveResult('back', Format(P.Previous()));
        ObserveResult('value', P.Lines.Descr.Value());
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('away', 'Yes');
        Observer.Expect('log-away', 'NEW(K2 0) AGCR(K2 0)');
        Observer.Expect('last there', 'No');
        Observer.Expect('log-last there', '');
        Observer.Expect('back', 'Yes');
        Observer.Expect('log-back', 'AGCR(K1 10000)');
        Observer.Expect('value', 'added');
        Observer.Expect('log-value', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K2;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_GoToSameRow()
    // CLAIM: a line stored while the page is open; GoToKey of the host onto the row it stands on.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        ObserveResult('goto', Format(P.GoToKey('H1')));
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('goto', 'Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when the host moves, and shows the line.
        Observer.Expect('log-goto', 'AGCR(K1 10000) AGCR(K1 10000)');
        Observer.Expect('last', 'Yes');
#else
        Observer.Expect('log-goto', '');
        Observer.Expect('last', 'No');
#endif
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_Refresh_NextSameLinkValue()
    // CLAIM: a line stored while the page is open; after a refresh a host row with the same link value reads nothing, also on 29.0.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        ObserveResult('move', Format(P.Next()));
        ObserveResult('last', Format(P.Lines.Last()));
        ObserveResult('back', Format(P.Previous()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('move', 'Yes');
        Observer.Expect('log-move', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('back', 'Yes');
        Observer.Expect('log-back', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;K1 10000:added;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Factbox_LineStored_Deleted_Refresh()
    // CLAIM: a line stored while the page is open; the line is deleted after a refresh showed it: the next refresh runs the blank line twice, without a validation.
    var
        P: TestPage "PGF Document Kind Factbox";
    begin
        Initialize();
        SeedTwoHosts('all', 0);
        P.OpenEdit();
        ObserveResult('open', '');
        AddLine('K1');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        DeleteLines();
        ObserveResult('delete', '');
        P.RefreshPage.Invoke();
        ObserveResult('refresh again', '');
        ObserveResult('last', Format(P.Lines.Last()));
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('log-refresh', 'AGCR(K1 10000)');
        Observer.Expect('log-delete', '');
        Observer.Expect('log-refresh again', 'NEW(K1 0) AGCR(K1 0) NEW(K1 0) AGCR(K1 0)');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_PartLast()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_PartFirst()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.First()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_PartNext()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.Next()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_PartFieldValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', P.Lines.Descr.Value());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_PartFieldEditable()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.Descr.Editable()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_OtherPartLast()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Quiet.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_OtherPartFieldValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_HostFieldValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', P.Note.Value());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'typed');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_PartNew()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(TryHostTypedCard(P, 0)));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('error', 'New method failed because Insert is not allowed. Page = PGF Link Part, Id = 56709.');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_PartSetValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(TryHostTypedCard(P, 1)));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('error', 'The row does not exist on the TestPage.');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostTyped_OtherPartSetValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(TryHostTypedCard(P, 2)));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;part;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_PartLast()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_PartFirst()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.First()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_PartNext()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.Next()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_PartFieldValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', P.Lines.Descr.Value());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_PartFieldEditable()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Lines.Descr.Editable()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_OtherPartLast()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(P.Quiet.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_OtherPartFieldValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_HostFieldValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', P.Note.Value());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'typed');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_PartNew()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(TryHostTypedDocument(P, 0)));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('error', 'New method failed because Insert is not allowed. Page = PGF Link Part, Id = 56709.');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_PartSetValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(TryHostTypedDocument(P, 1)));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('error', 'The row does not exist on the TestPage.');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostTyped_OtherPartSetValue()
    // CLAIM: whether the change the test typed into the host is stored at this call, beside a failed link value.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        ObserveResult('open', '');
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        ObserveResult('call', Format(TryHostTypedDocument(P, 2)));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-open', 'V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('log-note', '');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;part;quiet 2;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryHostTypedCard(var P: TestPage "PGF Card Linked After"; Call: Integer)
    begin
        case Call of
            0:
                P.Lines.New();
            1:
                P.Lines.Descr.SetValue('part');
            2:
                P.Quiet.Descr.SetValue('part');
        end;
    end;

    [TryFunction]
    local procedure TryHostTypedDocument(var P: TestPage "PGF Document Linked After"; Call: Integer)
    begin
        case Call of
            0:
                P.Lines.New();
            1:
                P.Lines.Descr.SetValue('part');
            2:
                P.Quiet.Descr.SetValue('part');
        end;
    end;

    local procedure AddSecondLine(LinkValue: Code[10])
    var
        LinkRow: Record "PGF Link Row";
    begin
        LinkRow."Head Code" := LinkValue;
        LinkRow."Line No." := 20000;
        LinkRow.Descr := 'second';
        LinkRow.Insert();
    end;

    local procedure DeleteLines()
    var
        LinkRow: Record "PGF Link Row";
    begin
        LinkRow.DeleteAll();
    end;

    local procedure SetKind(HostCode: Code[10]; NewKind: Code[10])
    var
        HostRow: Record "PGF Host Row";
    begin
        HostRow.Get(HostCode);
        HostRow.Kind := NewKind;
        HostRow.Modify();
    end;
}

table 56701 "PGF Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Note; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Kind; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 56702 "PGF Link Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('V(' + "Head Code" + ')');
                Log.RaiseFor("Head Code");
            end;
        }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
        field(4; Kind; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('K(' + Kind + ')');
                Log.RaiseFor(Kind);
            end;
        }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

table 56703 "PGF Quiet Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

table 56704 "PGF Known Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 56705 "PGF Relation Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "PGF Known Code";

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('V(' + "Head Code" + ')');
                Log.RaiseFor("Head Code");
            end;
        }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

table 56706 "PGF Kind First Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('K(' + Kind + ' ' + "Head Code" + ')');
                Log.RaiseFor(Kind);
            end;
        }
        field(2; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('V(' + Kind + ' ' + "Head Code" + ')');
                Log.RaiseFor("Head Code");
            end;
        }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Kind, "Head Code", "Line No.") { Clustered = true; }
    }
}

table 56707 "PGF Code First Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('K(' + Kind + ' ' + "Head Code" + ')');
                Log.RaiseFor(Kind);
            end;
        }
        field(2; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('V(' + Kind + ' ' + "Head Code" + ')');
                Log.RaiseFor("Head Code");
            end;
        }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", Kind, "Line No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: the log of the pages below, which "PGF Typed Host Tests" (codeunit 56282) opens too; every test resets it before it opens a page.
codeunit 56001 "PGF Link Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Refused: Text;
        TestNo: Integer;

    procedure Reset(NewRefused: Text)
    begin
        TestNo += 1;
        Entries := '';
        Refused := NewRefused;
    end;

    procedure RaiseFor(LinkValue: Code[10])
    begin
        if (Refused = 'all') or ((LinkValue <> '') and (Refused = LinkValue)) then
            Error('The link value %1 is refused.', LinkValue);
    end;

    procedure CurrentTest(): Integer
    begin
        exit(TestNo);
    end;

    procedure AddFrom(OpenedInTest: Integer; Line: Text)
    begin
        // BC may run the triggers of a part of an earlier test's page once more while the next test opens its page.
        if OpenedInTest = TestNo then
            Add(Line);
    end;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

page 56709 "PGF Link Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGF Link Log";
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        OpenedInTest: Integer;
}

page 56710 "PGF Quiet Part"
{
    PageType = ListPart;
    SourceTable = "PGF Quiet Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGF Link Log";
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'Q.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'Q.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        OpenedInTest: Integer;
}

page 56711 "PGF Relation Part"
{
    PageType = ListPart;
    SourceTable = "PGF Relation Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGF Link Log";
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        OpenedInTest: Integer;
}

page 56712 "PGF Kind First Part"
{
    PageType = ListPart;
    SourceTable = "PGF Kind First Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGF Link Log";
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        OpenedInTest: Integer;
}

page 56713 "PGF Code First Part"
{
    PageType = ListPart;
    SourceTable = "PGF Code First Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGF Link Log";
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        OpenedInTest: Integer;
}

page 56714 "PGF Card Kind Link"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56715 "PGF Card Second Link"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56716 "PGF Card Const Link"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = const('K1');
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56717 "PGF Card Kind Quiet"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56718 "PGF Card Lines Only"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56719 "PGF Card Linked Before"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56720 "PGF Card Linked After"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56721 "PGF Card Unlinked Before"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                UpdatePropagation = Both;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56722 "PGF Card Unlinked After"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56723 "PGF Card Four Parts"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet1; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet2; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet3; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56724 "PGF Card Both Fail"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines2; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56725 "PGF Card Kind After"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines2; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56726 "PGF Card Quiet Factbox"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
        area(FactBoxes)
        {
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56727 "PGF Card Lines Factbox"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(UpdatePart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56728 "PGF Card Relation Link"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Relation Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56729 "PGF Card Relation Quiet"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Relation Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56730 "PGF Card Kind First LK"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Kind First Part")
            {
                ApplicationArea = All;
                SubPageLink = Kind = field(Kind), "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56731 "PGF Card Kind First LC"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Kind First Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56732 "PGF Card Code First LK"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Code First Part")
            {
                ApplicationArea = All;
                SubPageLink = Kind = field(Kind), "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56733 "PGF Card Code First LC"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Code First Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56734 "PGF Document Kind Link"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56735 "PGF Document Second Link"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56736 "PGF Document Const Link"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = const('K1');
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56737 "PGF Document Kind Quiet"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56738 "PGF Document Lines Only"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56739 "PGF Document Linked Before"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56740 "PGF Document Linked After"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56741 "PGF Document Unlinked Before"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                UpdatePropagation = Both;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56742 "PGF Document Unlinked After"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56743 "PGF Document Four Parts"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet1; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet2; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet3; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56744 "PGF Document Both Fail"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines2; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56745 "PGF Document Kind After"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines2; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56746 "PGF Document Quiet Factbox"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
        area(FactBoxes)
        {
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56747 "PGF Document Lines Factbox"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(UpdatePart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56748 "PGF Document Relation Link"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Relation Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56749 "PGF Document Relation Quiet"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Relation Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56750 "PGF Document Kind First LK"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Kind First Part")
            {
                ApplicationArea = All;
                SubPageLink = Kind = field(Kind), "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56751 "PGF Document Kind First LC"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Kind First Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56752 "PGF Document Code First LK"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Code First Part")
            {
                ApplicationArea = All;
                SubPageLink = Kind = field(Kind), "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56753 "PGF Document Code First LC"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Code First Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56754 "PGF Link Card Part"
{
    PageType = CardPart;
    SourceTable = "PGF Link Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGF Link Log";
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGF Link Log";
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        OpenedInTest: Integer;
}

page 56755 "PGF Card Quiet And Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56756 "PGF Card Card Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56757 "PGF Card Quiet Card Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56758 "PGF Card Two Boxes"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56759 "PGF Card Lines Relation"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Relation Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56760 "PGF Document Quiet And Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56761 "PGF Document Card Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56762 "PGF Document Quiet Card Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56763 "PGF Document Two Boxes"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56764 "PGF Document Lines Relation"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Relation Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56765 "PGF Card Kind Factbox"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56766 "PGF Document Kind Factbox"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ChangeKind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
            action(ChangeNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.Update(true);
                end;
            }
            action(SaveNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'code';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }
}

page 56230 "PGF Link Plain Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56231 "PGF Relation Plain Part"
{
    PageType = ListPart;
    SourceTable = "PGF Relation Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56232 "PGF Link Split Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56233 "PGF Relation Split Part"
{
    PageType = ListPart;
    SourceTable = "PGF Relation Row";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56234 "PGF Link Delayed Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56235 "PGF Relation Delayed Part"
{
    PageType = ListPart;
    SourceTable = "PGF Relation Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56236 "PGF Card Plain Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56237 "PGF Card Plain Rel"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Relation Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56238 "PGF Card Split Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Split Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56239 "PGF Card Split Rel"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Relation Split Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56240 "PGF Card Delayed Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Delayed Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56241 "PGF Card Delayed Rel"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Relation Delayed Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56242 "PGF Document Plain Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56243 "PGF Document Plain Rel"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Relation Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56244 "PGF Document Split Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Split Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56245 "PGF Document Split Rel"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Relation Split Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56246 "PGF Document Delayed Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF Link Delayed Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56247 "PGF Document Delayed Rel"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Relation Delayed Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56248 "PGF Quiet Plain Part"
{
    PageType = ListPart;
    SourceTable = "PGF Quiet Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'Q.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'Q.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56249 "PGF Quiet Delayed Part"
{
    PageType = ListPart;
    SourceTable = "PGF Quiet Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'Q.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'Q.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56250 "PGF Card Plain Plain Pair"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56251 "PGF Card Split Delayed Pair"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Split Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Delayed Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56252 "PGF Card Both Plain Pair"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56253 "PGF Docu Plain Plain Pair"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56254 "PGF Docu Split Delayed Pair"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Split Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Delayed Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56255 "PGF Docu Both Plain Pair"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGF Quiet Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56256 "PGF AGCR Update Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
        CurrPage.Update(false);
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56257 "PGF AGCR UpdateSave Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
        CurrPage.Update(true);
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56258 "PGF AGCR SaveRecord Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
        CurrPage.SaveRecord();
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56259 "PGF NEW Update Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
        CurrPage.Update(false);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56260 "PGF NEW UpdateSave Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
        CurrPage.Update(true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56261 "PGF NEW SaveRecord Part"
{
    PageType = ListPart;
    SourceTable = "PGF Link Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
        CurrPage.SaveRecord();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56262 "PGF Card AGCR Update Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF AGCR Update Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56263 "PGF Card AGCR UpdateSave Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF AGCR UpdateSave Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56264 "PGF Card AGCR SaveRecord Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF AGCR SaveRecord Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56265 "PGF Card NEW Update Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF NEW Update Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56266 "PGF Card NEW UpdateSave Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF NEW UpdateSave Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56267 "PGF Card NEW SaveRecord Box"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF NEW SaveRecord Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56268 "PGF Docu AGCR Update Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF AGCR Update Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56269 "PGF Docu AGCR UpdateSave Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF AGCR UpdateSave Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56270 "PGF Docu AGCR SaveRecord Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF AGCR SaveRecord Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56271 "PGF Docu NEW Update Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF NEW Update Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56272 "PGF Docu NEW UpdateSave Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF NEW UpdateSave Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56273 "PGF Docu NEW SaveRecord Box"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGF NEW SaveRecord Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

table 56274 "PGF Low Kind Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('K(' + Kind + ')');
                Log.RaiseFor(Kind);
            end;
        }
        field(2; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGF Link Log";
            begin
                Log.Add('V(' + Kind + ' ' + "Head Code" + ')');
                Log.RaiseFor("Head Code");
            end;
        }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

page 56275 "PGF Low Kind Part"
{
    PageType = ListPart;
    SourceTable = "PGF Low Kind Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(OpenedInTest, 'NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(OpenedInTest, 'AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "PGF Link Log";
        OpenedInTest: Integer;
}

page 56276 "PGF Card Low Kind"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Low Kind Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 56277 "PGF Document Low Kind"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Low Kind Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
