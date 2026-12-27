// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects of ReportInherentTwins10Objects.al
// Probe: runner PR 10501, round 10, the answers to the maintainer's review of the first nine rounds. In an UNRESTRICTED session, does a report that declares InherentPermissions = X
//   (X), InherentEntitlements = X (E) or both (B) behave like its twin without the property (N)? Every cell runs one call on the twin and on the declaring report (reports of one
//   family have the same dataset and triggers) and records: ok or the error code, the log of the report triggers, the result of the call and, for SaveAs, the dataset of the Xml
//   (data items and columns in the order of the file; "(" and ")" mark nested data items). Forms: Run = Report.Run(Id, false); SA = SaveAs to Xml without a RecordRef, the result used;
//   SAR = SaveAs to Xml with a RecordRef of the first data item's table, the result used. RN = a report with a rendering section (DefaultRenderingLayout), LP = a report with
//   DefaultLayout = RDLC and RDLCLayout.
// Group 1 (G1_): the structure of the data items: two, three and five top-level items over one table without a link, a linked child and grandchild, a chain of five, a parent with four
//   children, nested items below the first of two top-level items, five items in two trees, nested temporary items.
// Group 3 (G3_): the result of SaveAs dropped or used; cells 12 (R4's features with R9's OnPreReport, LP) and 12b (a report with a rendering section and R9's OnPreReport), each without and with an error in OnPreReport.
// Group 4 (G4_): the first use of a report variable (cells 13 to 18): a public procedure or function sets a value, then UseRequestPage(false) and Run; what OnPreReport and OnPostReport saw is logged.
// Group 5 (G5_): item views and links (second key, descending, two link pairs), a nested temporary item over the table of its parent, RecordRef states (filter, second key, descending, last row), ProcessingOnly bodies
//   (DeleteAll, a query, an interface call with Insert(true), Message, Confirm, all together) and the test method attribute TestPermissions (Disabled, Restrictive, NonRestrictive).
// Group 2 (G2_): bodies that write: OnPreReport with Insert, Modify and Delete, with Commit(), OnPostReport (codeunit call, read, write, error), the request page triggers, a reportextension and the item triggers;
//   the rows of the written table are logged during the call (wr=) and after it (after=), and each body once without and once with an error (F).
// Facts: measured on BC 29.0, see the Expect lines (the 27.5 and 28.5 legs come from the CI run of this pull request).
// BC versions: 27, 28, 29

codeunit 90007 "LT RIT Twin10 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
        Blob: Codeunit "Temp Blob";
        OpResult: Text;

    local procedure Res(What: Text)
    begin
        OpResult := What;
    end;

    local procedure SeedRows()
    var
        Row: Record "LT RIT T10 Row";
        I: Integer;
        Grps: array[6] of Integer;
        Vals: array[6] of Text[10];
    begin
        Row.DeleteAll();
        Grps[1] := 1;
        Grps[2] := 1;
        Grps[3] := 1;
        Grps[4] := 2;
        Grps[5] := 2;
        Grps[6] := 3;
        Vals[1] := 'a';
        Vals[2] := 'b';
        Vals[3] := 'c';
        Vals[4] := 'd';
        Vals[5] := 'e';
        Vals[6] := 'f';
        for I := 1 to 6 do begin
            Row."No." := I;
            Row.Grp := Grps[I];
            Row.Val := Vals[I];
            Row.Insert();
        end;
    end;

    local procedure SeedWr()
    var
        Wr: Record "LT RIT T10 Wr";
        Oth: Record "LT RIT T10 Oth";
        I: Integer;
    begin
        Wr.DeleteAll();
        Oth.DeleteAll();
        for I := 1 to 2 do begin
            Wr."No." := I;
            Wr.Txt := Format(I);
            Wr.Insert();
        end;
        for I := 1 to 3 do begin
            Oth."No." := I;
            Oth.Txt := Format(I);
            Oth.Insert();
        end;
        Commit();
    end;

    local procedure WrRows() Result: Text
    var
        Wr: Record "LT RIT T10 Wr";
    begin
        if Wr.FindSet() then
            repeat
                Result += Format(Wr."No.") + ':' + Wr.Txt + ';';
            until Wr.Next() = 0;
    end;

    local procedure IdOf(Fam: Text; V: Text): Integer
    begin
        case Fam of
            'G1S1RN':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S1RN N");
                    'X':
                        exit(Report::"LT RIT T10 G1S1RN X");
                    'E':
                        exit(Report::"LT RIT T10 G1S1RN E");
                    'B':
                        exit(Report::"LT RIT T10 G1S1RN B");
                end;
            'G1S1LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S1LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S1LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S1LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S1LP B");
                end;
            'G1S2RN':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S2RN N");
                    'X':
                        exit(Report::"LT RIT T10 G1S2RN X");
                    'E':
                        exit(Report::"LT RIT T10 G1S2RN E");
                    'B':
                        exit(Report::"LT RIT T10 G1S2RN B");
                end;
            'G1S2LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S2LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S2LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S2LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S2LP B");
                end;
            'G1S3RN':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S3RN N");
                    'X':
                        exit(Report::"LT RIT T10 G1S3RN X");
                    'E':
                        exit(Report::"LT RIT T10 G1S3RN E");
                    'B':
                        exit(Report::"LT RIT T10 G1S3RN B");
                end;
            'G1S3LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S3LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S3LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S3LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S3LP B");
                end;
            'G1S4RN':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S4RN N");
                    'X':
                        exit(Report::"LT RIT T10 G1S4RN X");
                    'E':
                        exit(Report::"LT RIT T10 G1S4RN E");
                    'B':
                        exit(Report::"LT RIT T10 G1S4RN B");
                end;
            'G1S4LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S4LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S4LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S4LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S4LP B");
                end;
            'G1S5RN':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S5RN N");
                    'X':
                        exit(Report::"LT RIT T10 G1S5RN X");
                    'E':
                        exit(Report::"LT RIT T10 G1S5RN E");
                    'B':
                        exit(Report::"LT RIT T10 G1S5RN B");
                end;
            'G1S5LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S5LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S5LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S5LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S5LP B");
                end;
            'G1S6LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S6LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S6LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S6LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S6LP B");
                end;
            'G1S7LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S7LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S7LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S7LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S7LP B");
                end;
            'G1S8RN':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S8RN N");
                    'X':
                        exit(Report::"LT RIT T10 G1S8RN X");
                    'E':
                        exit(Report::"LT RIT T10 G1S8RN E");
                    'B':
                        exit(Report::"LT RIT T10 G1S8RN B");
                end;
            'G1S8LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S8LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S8LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S8LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S8LP B");
                end;
            'G1S9LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S9LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S9LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S9LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S9LP B");
                end;
            'G1S10LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G1S10LP N");
                    'X':
                        exit(Report::"LT RIT T10 G1S10LP X");
                    'E':
                        exit(Report::"LT RIT T10 G1S10LP E");
                    'B':
                        exit(Report::"LT RIT T10 G1S10LP B");
                end;
            'G312':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G312 N");
                    'X':
                        exit(Report::"LT RIT T10 G312 X");
                    'E':
                        exit(Report::"LT RIT T10 G312 E");
                    'B':
                        exit(Report::"LT RIT T10 G312 B");
                end;
            'G312F':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G312F N");
                    'X':
                        exit(Report::"LT RIT T10 G312F X");
                    'E':
                        exit(Report::"LT RIT T10 G312F E");
                    'B':
                        exit(Report::"LT RIT T10 G312F B");
                end;
            'G312b':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G312b N");
                    'X':
                        exit(Report::"LT RIT T10 G312b X");
                    'E':
                        exit(Report::"LT RIT T10 G312b E");
                    'B':
                        exit(Report::"LT RIT T10 G312b B");
                end;
            'G312bF':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G312bF N");
                    'X':
                        exit(Report::"LT RIT T10 G312bF X");
                    'E':
                        exit(Report::"LT RIT T10 G312bF E");
                    'B':
                        exit(Report::"LT RIT T10 G312bF B");
                end;
            'G519':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G519 N");
                    'X':
                        exit(Report::"LT RIT T10 G519 X");
                    'E':
                        exit(Report::"LT RIT T10 G519 E");
                    'B':
                        exit(Report::"LT RIT T10 G519 B");
                end;
            'G520':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G520 N");
                    'X':
                        exit(Report::"LT RIT T10 G520 X");
                    'E':
                        exit(Report::"LT RIT T10 G520 E");
                    'B':
                        exit(Report::"LT RIT T10 G520 B");
                end;
            'G521':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G521 N");
                    'X':
                        exit(Report::"LT RIT T10 G521 X");
                    'E':
                        exit(Report::"LT RIT T10 G521 E");
                    'B':
                        exit(Report::"LT RIT T10 G521 B");
                end;
            'G528LP':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G528LP N");
                    'X':
                        exit(Report::"LT RIT T10 G528LP X");
                    'E':
                        exit(Report::"LT RIT T10 G528LP E");
                    'B':
                        exit(Report::"LT RIT T10 G528LP B");
                end;
            'G528PO':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G528PO N");
                    'X':
                        exit(Report::"LT RIT T10 G528PO X");
                    'E':
                        exit(Report::"LT RIT T10 G528PO E");
                    'B':
                        exit(Report::"LT RIT T10 G528PO B");
                end;
            'G522':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G522 N");
                    'X':
                        exit(Report::"LT RIT T10 G522 X");
                    'E':
                        exit(Report::"LT RIT T10 G522 E");
                    'B':
                        exit(Report::"LT RIT T10 G522 B");
                end;
            'G523':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G523 N");
                    'X':
                        exit(Report::"LT RIT T10 G523 X");
                    'E':
                        exit(Report::"LT RIT T10 G523 E");
                    'B':
                        exit(Report::"LT RIT T10 G523 B");
                end;
            'G524':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G524 N");
                    'X':
                        exit(Report::"LT RIT T10 G524 X");
                    'E':
                        exit(Report::"LT RIT T10 G524 E");
                    'B':
                        exit(Report::"LT RIT T10 G524 B");
                end;
            'G525':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G525 N");
                    'X':
                        exit(Report::"LT RIT T10 G525 X");
                    'E':
                        exit(Report::"LT RIT T10 G525 E");
                    'B':
                        exit(Report::"LT RIT T10 G525 B");
                end;
            'G526':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G526 N");
                    'X':
                        exit(Report::"LT RIT T10 G526 X");
                    'E':
                        exit(Report::"LT RIT T10 G526 E");
                    'B':
                        exit(Report::"LT RIT T10 G526 B");
                end;
            'G527':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G527 N");
                    'X':
                        exit(Report::"LT RIT T10 G527 X");
                    'E':
                        exit(Report::"LT RIT T10 G527 E");
                    'B':
                        exit(Report::"LT RIT T10 G527 B");
                end;
            'G211':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211 N");
                    'X':
                        exit(Report::"LT RIT T10 G211 X");
                    'E':
                        exit(Report::"LT RIT T10 G211 E");
                    'B':
                        exit(Report::"LT RIT T10 G211 B");
                end;
            'G211RN':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211RN N");
                    'X':
                        exit(Report::"LT RIT T10 G211RN X");
                    'E':
                        exit(Report::"LT RIT T10 G211RN E");
                    'B':
                        exit(Report::"LT RIT T10 G211RN B");
                end;
            'G211a':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211a N");
                    'X':
                        exit(Report::"LT RIT T10 G211a X");
                    'E':
                        exit(Report::"LT RIT T10 G211a E");
                    'B':
                        exit(Report::"LT RIT T10 G211a B");
                end;
            'G211b1':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211b1 N");
                    'X':
                        exit(Report::"LT RIT T10 G211b1 X");
                    'E':
                        exit(Report::"LT RIT T10 G211b1 E");
                    'B':
                        exit(Report::"LT RIT T10 G211b1 B");
                end;
            'G211b2':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211b2 N");
                    'X':
                        exit(Report::"LT RIT T10 G211b2 X");
                    'E':
                        exit(Report::"LT RIT T10 G211b2 E");
                    'B':
                        exit(Report::"LT RIT T10 G211b2 B");
                end;
            'G211b3':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211b3 N");
                    'X':
                        exit(Report::"LT RIT T10 G211b3 X");
                    'E':
                        exit(Report::"LT RIT T10 G211b3 E");
                    'B':
                        exit(Report::"LT RIT T10 G211b3 B");
                end;
            'G211b4':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211b4 N");
                    'X':
                        exit(Report::"LT RIT T10 G211b4 X");
                    'E':
                        exit(Report::"LT RIT T10 G211b4 E");
                    'B':
                        exit(Report::"LT RIT T10 G211b4 B");
                end;
            'G211c':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211c N");
                    'X':
                        exit(Report::"LT RIT T10 G211c X");
                    'E':
                        exit(Report::"LT RIT T10 G211c E");
                    'B':
                        exit(Report::"LT RIT T10 G211c B");
                end;
            'G211d':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211d N");
                    'X':
                        exit(Report::"LT RIT T10 G211d X");
                    'E':
                        exit(Report::"LT RIT T10 G211d E");
                    'B':
                        exit(Report::"LT RIT T10 G211d B");
                end;
            'G211e':
                case V of
                    'N':
                        exit(Report::"LT RIT T10 G211e N");
                    'X':
                        exit(Report::"LT RIT T10 G211e X");
                    'E':
                        exit(Report::"LT RIT T10 G211e E");
                    'B':
                        exit(Report::"LT RIT T10 G211e B");
                end;
        end;
    end;

    // The outcome of one call: ok or the error code, the log of the reports, what the call returned.
    local procedure Outcome10(Fam: Text; Form: Text; V: Text) Result: Text
    var
        Verdict: Text;
    begin
        if not Form.StartsWith('T28') then
            SeedRows();
        if Fam.StartsWith('G2') then
            SeedWr();
        Switch.SetFail(Fam.EndsWith('F') or Form.EndsWith('F'));
        Log.Take();
        OpResult := '';
        ClearLastError();
        asserterror Dispatch10(Form, IdOf(Fam, V), V);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else begin
            Verdict := 'error ' + GetLastErrorCode();
            if GetLastErrorText().Contains('LT RIT T10 boom') then
                Verdict += ' own';
        end;
        Switch.SetFail(false);
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
        if Fam.StartsWith('G2') then
            Result += ' | after=' + WrRows();
    end;

    local procedure Twin10(Fam: Text; Form: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome10(Fam, Form, 'N');
        OutcomeB := Outcome10(Fam, Form, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch10(Form: Text; Id: Integer; V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Ri: Record Integer;
        Row: Record "LT RIT T10 Row";
        Ins: Record "LT RIT T10 Ins";
        Bln: Boolean;
    begin
        case Form of
            'C13':
                OpG4C13(V);
            'C14':
                OpG4C14(V);
            'C15':
                OpG4C15(V);
            'C16':
                OpG4C16(V);
            'C17':
                OpG4C17(V);
            'C18':
                OpG4C18(V);
            'RUNW', 'RUNWF':
                begin
                    Report.Run(Id, false);
                    Res('wr=' + WrRows());
                end;
            'RUNREQ':
                begin
                    Report.Run(Id, true);
                    Res('wr=' + WrRows());
                end;
            'SAW', 'SAWF', 'SARW', 'SARWF':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    if Form in ['SARW', 'SARWF'] then begin
                        Ref.Open(Database::"LT RIT T10 Row");
                        Bln := Report.SaveAs(Id, '', ReportFormat::Xml, Out, Ref);
                        Ref.Close();
                    end else
                        Bln := Report.SaveAs(Id, '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' wr=' + WrRows() + ' xml=' + XmlText10());
                end;
            'Run':
                Report.Run(Id, false);
            'POR':
                begin
                    Ins.DeleteAll();
                    Report.Run(Id, false);
                    Res('rows=' + Format(Row.Count()) + ' ins=' + Format(Ins.Count()));
                end;
            'T28SA':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Id, '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText10());
                end;
            'T28PO':
                Report.Run(Id, false);
            'S21aU', 'S21aD', 'S21bU', 'S21cU', 'S21dD':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::"LT RIT T10 Row");
                    Ref.Field(2).SetFilter('1 | 3');
                    if not (Form in ['S21bU']) then begin
                        Ref.CurrentKeyIndex(2);
                        Ref.Ascending(false);
                    end;
                    if Form = 'S21cU' then
                        Ref.Field(2).SetFilter('');
                    if Form <> 'S21cU' then
                        Ref.FindLast();
                    if Form in ['S21aU', 'S21bU', 'S21cU'] then begin
                        Bln := Report.SaveAs(Id, '', ReportFormat::Xml, Out, Ref);
                        Res('ret=' + Format(Bln) + ' xml=' + XmlText10());
                    end else begin
                        Report.SaveAs(Id, '', ReportFormat::Xml, Out, Ref);
                        Res('written=' + Format(Blob.Length() > 0) + ' xml=' + XmlText10());
                    end;
                    Res(OpResult + ' ref=' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Ascending()));
                end;

            'SA':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Id, '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText10());
                end;
            'SAD':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Report.SaveAs(Id, '', ReportFormat::Xml, Out);
                    Res('written=' + Format(Blob.Length() > 0) + ' xml=' + XmlText10());
                end;
            'SARID', 'SARI':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Ref.GetTable(Ri);
                    if Form = 'SARI' then begin
                        Bln := Report.SaveAs(Id, '', ReportFormat::Xml, Out, Ref);
                        Res('ret=' + Format(Bln) + ' written=' + Format(Blob.Length() > 0) + ' xml=' + XmlText10());
                    end else begin
                        Report.SaveAs(Id, '', ReportFormat::Xml, Out, Ref);
                        Res('written=' + Format(Blob.Length() > 0) + ' xml=' + XmlText10());
                    end;
                end;
            'SAR':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::"LT RIT T10 Row");
                    Bln := Report.SaveAs(Id, '', ReportFormat::Xml, Out, Ref);
                    Ref.Close();
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText10());
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpG4C13(V: Text)
    var
        RN: Report "LT RIT T10 P2 N";
        RNb: Report "LT RIT T10 P2 N";
        RX: Report "LT RIT T10 P2 X";
        RXb: Report "LT RIT T10 P2 X";
        RE: Report "LT RIT T10 P2 E";
        REb: Report "LT RIT T10 P2 E";
        RB: Report "LT RIT T10 P2 B";
        RBb: Report "LT RIT T10 P2 B";
        Helper: Codeunit "LT RIT T10 P2 Helper";
    begin
        case V of
            'N':
                begin
                    RN.SetGlobal('G');
                    RN.UseRequestPage(false);
                    RN.Run();
                end;
            'X':
                begin
                    RX.SetGlobal('G');
                    RX.UseRequestPage(false);
                    RX.Run();
                end;
            'E':
                begin
                    RE.SetGlobal('G');
                    RE.UseRequestPage(false);
                    RE.Run();
                end;
            'B':
                begin
                    RB.SetGlobal('G');
                    RB.UseRequestPage(false);
                    RB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpG4C14(V: Text)
    var
        RN: Report "LT RIT T10 P2 N";
        RNb: Report "LT RIT T10 P2 N";
        RX: Report "LT RIT T10 P2 X";
        RXb: Report "LT RIT T10 P2 X";
        RE: Report "LT RIT T10 P2 E";
        REb: Report "LT RIT T10 P2 E";
        RB: Report "LT RIT T10 P2 B";
        RBb: Report "LT RIT T10 P2 B";
        Helper: Codeunit "LT RIT T10 P2 Helper";
    begin
        case V of
            'N':
                begin
                    Res('ret=' + Format(RN.Mark('G')));
                    RN.UseRequestPage(false);
                    RN.Run();
                end;
            'X':
                begin
                    Res('ret=' + Format(RX.Mark('G')));
                    RX.UseRequestPage(false);
                    RX.Run();
                end;
            'E':
                begin
                    Res('ret=' + Format(RE.Mark('G')));
                    RE.UseRequestPage(false);
                    RE.Run();
                end;
            'B':
                begin
                    Res('ret=' + Format(RB.Mark('G')));
                    RB.UseRequestPage(false);
                    RB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpG4C15(V: Text)
    var
        RN: Report "LT RIT T10 P2 N";
        RNb: Report "LT RIT T10 P2 N";
        RX: Report "LT RIT T10 P2 X";
        RXb: Report "LT RIT T10 P2 X";
        RE: Report "LT RIT T10 P2 E";
        REb: Report "LT RIT T10 P2 E";
        RB: Report "LT RIT T10 P2 B";
        RBb: Report "LT RIT T10 P2 B";
        Helper: Codeunit "LT RIT T10 P2 Helper";
    begin
        case V of
            'N':
                begin
                    Helper.SetN(RN, 'G');
                    RN.UseRequestPage(false);
                    RN.Run();
                end;
            'X':
                begin
                    Helper.SetX(RX, 'G');
                    RX.UseRequestPage(false);
                    RX.Run();
                end;
            'E':
                begin
                    Helper.SetE(RE, 'G');
                    RE.UseRequestPage(false);
                    RE.Run();
                end;
            'B':
                begin
                    Helper.SetB(RB, 'G');
                    RB.UseRequestPage(false);
                    RB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpG4C16(V: Text)
    var
        RN: Report "LT RIT T10 P2 N";
        RNb: Report "LT RIT T10 P2 N";
        RX: Report "LT RIT T10 P2 X";
        RXb: Report "LT RIT T10 P2 X";
        RE: Report "LT RIT T10 P2 E";
        REb: Report "LT RIT T10 P2 E";
        RB: Report "LT RIT T10 P2 B";
        RBb: Report "LT RIT T10 P2 B";
        Helper: Codeunit "LT RIT T10 P2 Helper";
    begin
        case V of
            'N':
                begin
                    RN.SetGlobal('one');
                    RNb.SetGlobal('two');
                    RN.UseRequestPage(false);
                    RN.Run();
                    RNb.UseRequestPage(false);
                    RNb.Run();
                end;
            'X':
                begin
                    RX.SetGlobal('one');
                    RXb.SetGlobal('two');
                    RX.UseRequestPage(false);
                    RX.Run();
                    RXb.UseRequestPage(false);
                    RXb.Run();
                end;
            'E':
                begin
                    RE.SetGlobal('one');
                    REb.SetGlobal('two');
                    RE.UseRequestPage(false);
                    RE.Run();
                    REb.UseRequestPage(false);
                    REb.Run();
                end;
            'B':
                begin
                    RB.SetGlobal('one');
                    RBb.SetGlobal('two');
                    RB.UseRequestPage(false);
                    RB.Run();
                    RBb.UseRequestPage(false);
                    RBb.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpG4C17(V: Text)
    var
        RN: Report "LT RIT T10 P2 N";
        RNb: Report "LT RIT T10 P2 N";
        RX: Report "LT RIT T10 P2 X";
        RXb: Report "LT RIT T10 P2 X";
        RE: Report "LT RIT T10 P2 E";
        REb: Report "LT RIT T10 P2 E";
        RB: Report "LT RIT T10 P2 B";
        RBb: Report "LT RIT T10 P2 B";
        Helper: Codeunit "LT RIT T10 P2 Helper";
    begin
        case V of
            'N':
                begin
                    RN.SetGlobal('one');
                    RNb.SetGlobal('two');
                    RNb.UseRequestPage(false);
                    RN.UseRequestPage(false);
                    RN.Run();
                    RNb.Run();
                end;
            'X':
                begin
                    RX.SetGlobal('one');
                    RXb.SetGlobal('two');
                    RXb.UseRequestPage(false);
                    RX.UseRequestPage(false);
                    RX.Run();
                    RXb.Run();
                end;
            'E':
                begin
                    RE.SetGlobal('one');
                    REb.SetGlobal('two');
                    REb.UseRequestPage(false);
                    RE.UseRequestPage(false);
                    RE.Run();
                    REb.Run();
                end;
            'B':
                begin
                    RB.SetGlobal('one');
                    RBb.SetGlobal('two');
                    RBb.UseRequestPage(false);
                    RB.UseRequestPage(false);
                    RB.Run();
                    RBb.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpG4C18(V: Text)
    var
        RN: Report "LT RIT T10 P2 N";
        RNb: Report "LT RIT T10 P2 N";
        RX: Report "LT RIT T10 P2 X";
        RXb: Report "LT RIT T10 P2 X";
        RE: Report "LT RIT T10 P2 E";
        REb: Report "LT RIT T10 P2 E";
        RB: Report "LT RIT T10 P2 B";
        RBb: Report "LT RIT T10 P2 B";
        Helper: Codeunit "LT RIT T10 P2 Helper";
    begin
        case V of
            'N':
                begin
                    RN.SetGlobal('A');
                    RN.SetOther('B');
                    RN.UseRequestPage(false);
                    RN.Run();
                end;
            'X':
                begin
                    RX.SetGlobal('A');
                    RX.SetOther('B');
                    RX.UseRequestPage(false);
                    RX.Run();
                end;
            'E':
                begin
                    RE.SetGlobal('A');
                    RE.SetOther('B');
                    RE.UseRequestPage(false);
                    RE.Run();
                end;
            'B':
                begin
                    RB.SetGlobal('A');
                    RB.SetOther('B');
                    RB.UseRequestPage(false);
                    RB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    [RequestPageHandler]
    procedure ReqHN(var Req: TestRequestPage "LT RIT T10 G211c N")
    begin
        Req.Opt.AssistEdit();
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure ReqHX(var Req: TestRequestPage "LT RIT T10 G211c X")
    begin
        Req.Opt.AssistEdit();
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure ReqHE(var Req: TestRequestPage "LT RIT T10 G211c E")
    begin
        Req.Opt.AssistEdit();
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure ReqHB(var Req: TestRequestPage "LT RIT T10 G211c B")
    begin
        Req.Opt.AssistEdit();
        Req.Cancel().Invoke();
    end;

    [MessageHandler]
    procedure MsgH(Msg: Text[1024])
    begin
        Log.Add('msg ' + Msg);
    end;

    [ConfirmHandler]
    procedure ConfYes(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('confirm ' + Question);
        Reply := true;
    end;

    [ConfirmHandler]
    procedure ConfNo(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('confirm ' + Question);
        Reply := false;
    end;

    local procedure XmlText10(): Text
    var
        InS: InStream;
        Line: Text;
        Txt: Text;
        Result: Text;
        P: Integer;
        PTok: array[7] of Integer;
        Best: Integer;
        Which: Integer;
        I: Integer;
        Q1: Integer;
        Q2: Integer;
        E1: Integer;
        Tok: array[7] of Text;
    begin
        Blob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Txt += Line;
        end;
        Tok[1] := '<DataItem ';
        Tok[2] := '<Column name="';
        Tok[3] := '<DataItems>';
        Tok[4] := '</DataItems>';
        Tok[5] := '<Label name="';
        Tok[6] := '<Labels>';
        Tok[7] := '</Labels>';
        P := 1;
        repeat
            Best := 0;
            Which := 0;
            for I := 1 to 7 do begin
                PTok[I] := Txt.IndexOf(Tok[I], P);
                if (PTok[I] > 0) and ((Best = 0) or (PTok[I] < Best)) then begin
                    Best := PTok[I];
                    Which := I;
                end;
            end;
            if Best > 0 then
                case Which of
                    1:
                        begin
                            Q1 := Txt.IndexOf('name="', Best);
                            Q2 := Txt.IndexOf('"', Q1 + 6);
                            Result += 'D:' + CopyStr(Txt, Q1 + 6, Q2 - Q1 - 6) + ' ';
                            P := Best + 10;
                        end;
                    2:
                        begin
                            Q1 := Best + 14;
                            Q2 := Txt.IndexOf('"', Q1);
                            E1 := Txt.IndexOf('</Column>', Q2);
                            Result += 'C:' + CopyStr(Txt, Q1, Q2 - Q1) + '=' + CopyStr(Txt, Q2 + 2, E1 - Q2 - 2) + ' ';
                            P := E1 + 9;
                        end;
                    3:
                        begin
                            Result += '( ';
                            P := Best + 11;
                        end;
                    4:
                        begin
                            Result += ') ';
                            P := Best + 12;
                        end;
                    5:
                        begin
                            Q1 := Best + 13;
                            Q2 := Txt.IndexOf('"', Q1);
                            E1 := Txt.IndexOf('</Label>', Q2);
                            Result += 'L:' + CopyStr(Txt, Q1, Q2 - Q1) + '=' + CopyStr(Txt, Q2 + 2, E1 - Q2 - 2) + ' ';
                            P := E1 + 8;
                        end;
                    6:
                        begin
                            Result += '[ ';
                            P := Best + 8;
                        end;
                    7:
                        begin
                            Result += '] ';
                            P := Best + 9;
                        end;
                end;
        until Best = 0;
        exit(Result);
    end;

    [Test]
    procedure G1_S1_RN_Run_X_vs_N()
    begin
        Twin10('G1S1RN', 'Run', 'X');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring X', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_Run_E_vs_N()
    begin
        Twin10('G1S1RN', 'Run', 'E');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring E', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_Run_B_vs_N()
    begin
        Twin10('G1S1RN', 'Run', 'B');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring B', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_SA_X_vs_N()
    begin
        Twin10('G1S1RN', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_SA_E_vs_N()
    begin
        Twin10('G1S1RN', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_SA_B_vs_N()
    begin
        Twin10('G1S1RN', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_SAR_X_vs_N()
    begin
        Twin10('G1S1RN', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_SAR_E_vs_N()
    begin
        Twin10('G1S1RN', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_RN_SAR_B_vs_N()
    begin
        Twin10('G1S1RN', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_LP_SA_X_vs_N()
    begin
        Twin10('G1S1LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_LP_SA_E_vs_N()
    begin
        Twin10('G1S1LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_LP_SA_B_vs_N()
    begin
        Twin10('G1S1LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_LP_SAR_X_vs_N()
    begin
        Twin10('G1S1LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_LP_SAR_E_vs_N()
    begin
        Twin10('G1S1LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S1_LP_SAR_B_vs_N()
    begin
        Twin10('G1S1LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_Run_X_vs_N()
    begin
        Twin10('G1S2RN', 'Run', 'X');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring X', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_Run_E_vs_N()
    begin
        Twin10('G1S2RN', 'Run', 'E');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring E', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_Run_B_vs_N()
    begin
        Twin10('G1S2RN', 'Run', 'B');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring B', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_SA_X_vs_N()
    begin
        Twin10('G1S2RN', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_SA_E_vs_N()
    begin
        Twin10('G1S2RN', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_SA_B_vs_N()
    begin
        Twin10('G1S2RN', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_SAR_X_vs_N()
    begin
        Twin10('G1S2RN', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_SAR_E_vs_N()
    begin
        Twin10('G1S2RN', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_RN_SAR_B_vs_N()
    begin
        Twin10('G1S2RN', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_LP_SA_X_vs_N()
    begin
        Twin10('G1S2LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_LP_SA_E_vs_N()
    begin
        Twin10('G1S2LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_LP_SA_B_vs_N()
    begin
        Twin10('G1S2LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_LP_SAR_X_vs_N()
    begin
        Twin10('G1S2LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_LP_SAR_E_vs_N()
    begin
        Twin10('G1S2LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S2_LP_SAR_B_vs_N()
    begin
        Twin10('G1S2LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:A C:ANo=3 C:AVal=c D:B C:BNo=4 C:BVal=d D:B C:BNo=5 C:BVal=e D:C C:CNo=6 C:CVal=f ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_Run_X_vs_N()
    begin
        Twin10('G1S3RN', 'Run', 'X');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring X', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_Run_E_vs_N()
    begin
        Twin10('G1S3RN', 'Run', 'E');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring E', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_Run_B_vs_N()
    begin
        Twin10('G1S3RN', 'Run', 'B');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring B', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_SA_X_vs_N()
    begin
        Twin10('G1S3RN', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_SA_E_vs_N()
    begin
        Twin10('G1S3RN', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_SA_B_vs_N()
    begin
        Twin10('G1S3RN', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_SAR_X_vs_N()
    begin
        Twin10('G1S3RN', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_SAR_E_vs_N()
    begin
        Twin10('G1S3RN', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_RN_SAR_B_vs_N()
    begin
        Twin10('G1S3RN', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_LP_SA_X_vs_N()
    begin
        Twin10('G1S3LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_LP_SA_E_vs_N()
    begin
        Twin10('G1S3LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_LP_SA_B_vs_N()
    begin
        Twin10('G1S3LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_LP_SAR_X_vs_N()
    begin
        Twin10('G1S3LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_LP_SAR_E_vs_N()
    begin
        Twin10('G1S3LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S3_LP_SAR_B_vs_N()
    begin
        Twin10('G1S3LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a D:A C:ANo=2 C:AVal=b D:B C:BNo=2 C:BVal=b D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d D:C C:CNo=5 C:CVal=e D:C C:CNo=6 C:CVal=f D:D C:DNo=1 C:DVal=a D:E C:ENo=3 C:EVal=c ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_RN_Run_X_vs_N()
    begin
        Twin10('G1S4RN', 'Run', 'X');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring X', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_RN_Run_E_vs_N()
    begin
        Twin10('G1S4RN', 'Run', 'E');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring E', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_RN_Run_B_vs_N()
    begin
        Twin10('G1S4RN', 'Run', 'B');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring B', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_RN_SA_X_vs_N()
    begin
        Twin10('G1S4RN', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_RN_SA_E_vs_N()
    begin
        Twin10('G1S4RN', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_RN_SA_B_vs_N()
    begin
        Twin10('G1S4RN', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_LP_SA_X_vs_N()
    begin
        Twin10('G1S4LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_LP_SA_E_vs_N()
    begin
        Twin10('G1S4LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_LP_SA_B_vs_N()
    begin
        Twin10('G1S4LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_LP_SAR_X_vs_N()
    begin
        Twin10('G1S4LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_LP_SAR_E_vs_N()
    begin
        Twin10('G1S4LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S4_LP_SAR_B_vs_N()
    begin
        Twin10('G1S4LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) D:P C:PNo=2 C:PVal=b ( D:C C:CNo=1 C:CVal=a ( D:G C:GNo=1 C:GVal=a ) D:C C:CNo=2 C:CVal=b ( D:G C:GNo=2 C:GVal=b ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_RN_Run_X_vs_N()
    begin
        Twin10('G1S5RN', 'Run', 'X');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring X', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_RN_Run_E_vs_N()
    begin
        Twin10('G1S5RN', 'Run', 'E');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring E', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_RN_Run_B_vs_N()
    begin
        Twin10('G1S5RN', 'Run', 'B');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring B', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_RN_SA_X_vs_N()
    begin
        Twin10('G1S5RN', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_RN_SA_E_vs_N()
    begin
        Twin10('G1S5RN', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_RN_SA_B_vs_N()
    begin
        Twin10('G1S5RN', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_LP_SA_X_vs_N()
    begin
        Twin10('G1S5LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_LP_SA_E_vs_N()
    begin
        Twin10('G1S5LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S5_LP_SA_B_vs_N()
    begin
        Twin10('G1S5LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:Q C:QNo=1 C:QVal=a ( D:R C:RNo=1 C:RVal=a ( D:S C:SNo=1 C:SVal=a ( D:T C:TNo=1 C:TVal=a ) ) ) ) D:P C:PNo=2 C:PVal=b ( D:Q C:QNo=2 C:QVal=b ( D:R C:RNo=2 C:RVal=b ( D:S C:SNo=2 C:SVal=b ( D:T C:TNo=2 C:TVal=b ) ) ) ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S6_LP_SA_X_vs_N()
    begin
        Twin10('G1S6LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S6_LP_SA_E_vs_N()
    begin
        Twin10('G1S6LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S6_LP_SA_B_vs_N()
    begin
        Twin10('G1S6LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S6_LP_SAR_X_vs_N()
    begin
        Twin10('G1S6LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S6_LP_SAR_E_vs_N()
    begin
        Twin10('G1S6LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S6_LP_SAR_B_vs_N()
    begin
        Twin10('G1S6LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:C1 C:C1No=1 C:C1Val=a D:C2 C:C2No=1 C:C2Val=a D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=1 C:C4Val=a ) D:P C:PNo=2 C:PVal=b ( D:C1 C:C1No=2 C:C1Val=b D:C2 C:C2No=2 C:C2Val=b D:C3 C:C3No=1 C:C3Val=a D:C3 C:C3No=2 C:C3Val=b D:C3 C:C3No=3 C:C3Val=c D:C4 C:C4No=2 C:C4Val=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S7_LP_SA_X_vs_N()
    begin
        Twin10('G1S7LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S7_LP_SA_E_vs_N()
    begin
        Twin10('G1S7LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S7_LP_SA_B_vs_N()
    begin
        Twin10('G1S7LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S7_LP_SAR_X_vs_N()
    begin
        Twin10('G1S7LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S7_LP_SAR_E_vs_N()
    begin
        Twin10('G1S7LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S7_LP_SAR_B_vs_N()
    begin
        Twin10('G1S7LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:A C:ANo=1 C:AVal=a ( D:N C:NNo=1 C:NVal=a ) D:A C:ANo=2 C:AVal=b ( D:N C:NNo=2 C:NVal=b ) D:B C:BNo=3 C:BVal=c D:B C:BNo=4 C:BVal=d ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_RN_Run_X_vs_N()
    begin
        Twin10('G1S8RN', 'Run', 'X');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring X', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_RN_Run_E_vs_N()
    begin
        Twin10('G1S8RN', 'Run', 'E');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring E', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_RN_Run_B_vs_N()
    begin
        Twin10('G1S8RN', 'Run', 'B');
        Observer.Expect('twin N', 'ok | log= | ');
        Observer.Expect('declaring B', 'ok | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_RN_SA_X_vs_N()
    begin
        Twin10('G1S8RN', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_RN_SA_E_vs_N()
    begin
        Twin10('G1S8RN', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_RN_SA_B_vs_N()
    begin
        Twin10('G1S8RN', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_LP_SA_X_vs_N()
    begin
        Twin10('G1S8LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_LP_SA_E_vs_N()
    begin
        Twin10('G1S8LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_LP_SA_B_vs_N()
    begin
        Twin10('G1S8LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_LP_SAR_X_vs_N()
    begin
        Twin10('G1S8LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_LP_SAR_E_vs_N()
    begin
        Twin10('G1S8LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S8_LP_SAR_B_vs_N()
    begin
        Twin10('G1S8LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:Top1 C:Top1No=1 C:Top1Val=a ( D:N1 C:N1No=1 C:N1Val=a D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top1 C:Top1No=2 C:Top1Val=b ( D:N1 C:N1No=2 C:N1Val=b D:N2 C:N2No=1 C:N2Val=a ( D:N3 C:N3No=1 C:N3Val=a ) D:N2 C:N2No=2 C:N2Val=b ( D:N3 C:N3No=2 C:N3Val=b ) ) D:Top2 C:Top2No=4 C:Top2Val=d ( D:N4 C:N4No=4 C:N4Val=d ) D:Top2 C:Top2No=5 C:Top2Val=e ( D:N4 C:N4No=5 C:N4Val=e ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S9_LP_SA_X_vs_N()
    begin
        Twin10('G1S9LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S9_LP_SA_E_vs_N()
    begin
        Twin10('G1S9LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S9_LP_SA_B_vs_N()
    begin
        Twin10('G1S9LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S9_LP_SAR_X_vs_N()
    begin
        Twin10('G1S9LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S9_LP_SAR_E_vs_N()
    begin
        Twin10('G1S9LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S9_LP_SAR_B_vs_N()
    begin
        Twin10('G1S9LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S10_LP_SA_X_vs_N()
    begin
        Twin10('G1S10LP', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S10_LP_SA_E_vs_N()
    begin
        Twin10('G1S10LP', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S10_LP_SA_B_vs_N()
    begin
        Twin10('G1S10LP', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S10_LP_SAR_X_vs_N()
    begin
        Twin10('G1S10LP', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S10_LP_SAR_E_vs_N()
    begin
        Twin10('G1S10LP', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G1_S10_LP_SAR_B_vs_N()
    begin
        Twin10('G1S10LP', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:L C:LNo=1 C:LVal=a ) D:P C:PNo=2 C:PVal=b ( D:L C:LNo=2 C:LVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_NoRef_Dropped_X_vs_N()
    begin
        Twin10('G312', 'SAD', 'X');
        Observer.Expect('twin N', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_NoRef_Dropped_E_vs_N()
    begin
        Twin10('G312', 'SAD', 'E');
        Observer.Expect('twin N', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_NoRef_Dropped_B_vs_N()
    begin
        Twin10('G312', 'SAD', 'B');
        Observer.Expect('twin N', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_NoRef_Used_X_vs_N()
    begin
        Twin10('G312', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_NoRef_Used_E_vs_N()
    begin
        Twin10('G312', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_NoRef_Used_B_vs_N()
    begin
        Twin10('G312', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=pre;fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_RecordRef_Dropped_X_vs_N()
    begin
        Twin10('G312', 'SARID', 'X');
        Observer.Expect('twin N', 'ok | log=pre;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=pre;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_RecordRef_Dropped_E_vs_N()
    begin
        Twin10('G312', 'SARID', 'E');
        Observer.Expect('twin N', 'ok | log=pre;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=pre;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_ok_RecordRef_Dropped_B_vs_N()
    begin
        Twin10('G312', 'SARID', 'B');
        Observer.Expect('twin N', 'ok | log=pre;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=pre;fill 2;rec 2; | written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_NoRef_Dropped_X_vs_N()
    begin
        Twin10('G312F', 'SAD', 'X');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring X', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_NoRef_Dropped_E_vs_N()
    begin
        Twin10('G312F', 'SAD', 'E');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring E', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_NoRef_Dropped_B_vs_N()
    begin
        Twin10('G312F', 'SAD', 'B');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring B', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_NoRef_Used_X_vs_N()
    begin
        Twin10('G312F', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_NoRef_Used_E_vs_N()
    begin
        Twin10('G312F', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_NoRef_Used_B_vs_N()
    begin
        Twin10('G312F', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_RecordRef_Dropped_X_vs_N()
    begin
        Twin10('G312F', 'SARID', 'X');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring X', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_RecordRef_Dropped_E_vs_N()
    begin
        Twin10('G312F', 'SARID', 'E');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring E', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12_err_RecordRef_Dropped_B_vs_N()
    begin
        Twin10('G312F', 'SARID', 'B');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring B', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_NoRef_Dropped_X_vs_N()
    begin
        Twin10('G312b', 'SAD', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3; | written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_NoRef_Dropped_E_vs_N()
    begin
        Twin10('G312b', 'SAD', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3; | written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_NoRef_Dropped_B_vs_N()
    begin
        Twin10('G312b', 'SAD', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3; | written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_NoRef_Used_X_vs_N()
    begin
        Twin10('G312b', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_NoRef_Used_E_vs_N()
    begin
        Twin10('G312b', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_NoRef_Used_B_vs_N()
    begin
        Twin10('G312b', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_RecordRef_Dropped_X_vs_N()
    begin
        Twin10('G312b', 'SARID', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 2; | written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_RecordRef_Dropped_E_vs_N()
    begin
        Twin10('G312b', 'SARID', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 2; | written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_ok_RecordRef_Dropped_B_vs_N()
    begin
        Twin10('G312b', 'SARID', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 2; | written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_NoRef_Dropped_X_vs_N()
    begin
        Twin10('G312bF', 'SAD', 'X');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring X', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_NoRef_Dropped_E_vs_N()
    begin
        Twin10('G312bF', 'SAD', 'E');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring E', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_NoRef_Dropped_B_vs_N()
    begin
        Twin10('G312bF', 'SAD', 'B');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring B', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_NoRef_Used_X_vs_N()
    begin
        Twin10('G312bF', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_NoRef_Used_E_vs_N()
    begin
        Twin10('G312bF', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_NoRef_Used_B_vs_N()
    begin
        Twin10('G312bF', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_RecordRef_Dropped_X_vs_N()
    begin
        Twin10('G312bF', 'SARID', 'X');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring X', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_RecordRef_Dropped_E_vs_N()
    begin
        Twin10('G312bF', 'SARID', 'E');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring E', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G3_12b_err_RecordRef_Dropped_B_vs_N()
    begin
        Twin10('G312bF', 'SARID', 'B');
        Observer.Expect('twin N', 'error Dialog own | log=pre; | ');
        Observer.Expect('declaring B', 'error Dialog own | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_13_Procedure_X_vs_N()
    begin
        Twin10('G4', 'C13', 'X');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('declaring X', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_13_Procedure_E_vs_N()
    begin
        Twin10('G4', 'C13', 'E');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('declaring E', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_13_Procedure_B_vs_N()
    begin
        Twin10('G4', 'C13', 'B');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('declaring B', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_14_Function_X_vs_N()
    begin
        Twin10('G4', 'C14', 'X');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ret=41');
        Observer.Expect('declaring X', 'ok | log=pre G/;post G/; | ret=41');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_14_Function_E_vs_N()
    begin
        Twin10('G4', 'C14', 'E');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ret=41');
        Observer.Expect('declaring E', 'ok | log=pre G/;post G/; | ret=41');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_14_Function_B_vs_N()
    begin
        Twin10('G4', 'C14', 'B');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ret=41');
        Observer.Expect('declaring B', 'ok | log=pre G/;post G/; | ret=41');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_15_VarParameter_X_vs_N()
    begin
        Twin10('G4', 'C15', 'X');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('declaring X', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_15_VarParameter_E_vs_N()
    begin
        Twin10('G4', 'C15', 'E');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('declaring E', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_15_VarParameter_B_vs_N()
    begin
        Twin10('G4', 'C15', 'B');
        Observer.Expect('twin N', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('declaring B', 'ok | log=pre G/;post G/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_16_TwoVariablesInOrder_X_vs_N()
    begin
        Twin10('G4', 'C16', 'X');
        Observer.Expect('twin N', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('declaring X', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_16_TwoVariablesInOrder_E_vs_N()
    begin
        Twin10('G4', 'C16', 'E');
        Observer.Expect('twin N', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('declaring E', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_16_TwoVariablesInOrder_B_vs_N()
    begin
        Twin10('G4', 'C16', 'B');
        Observer.Expect('twin N', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('declaring B', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_17_TwoVariablesInterleaved_X_vs_N()
    begin
        Twin10('G4', 'C17', 'X');
        Observer.Expect('twin N', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('declaring X', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_17_TwoVariablesInterleaved_E_vs_N()
    begin
        Twin10('G4', 'C17', 'E');
        Observer.Expect('twin N', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('declaring E', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_17_TwoVariablesInterleaved_B_vs_N()
    begin
        Twin10('G4', 'C17', 'B');
        Observer.Expect('twin N', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('declaring B', 'ok | log=pre one/;post one/;pre two/;post two/; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_18_TwoProcedures_X_vs_N()
    begin
        Twin10('G4', 'C18', 'X');
        Observer.Expect('twin N', 'ok | log=pre A/B;post A/B; | ');
        Observer.Expect('declaring X', 'ok | log=pre A/B;post A/B; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_18_TwoProcedures_E_vs_N()
    begin
        Twin10('G4', 'C18', 'E');
        Observer.Expect('twin N', 'ok | log=pre A/B;post A/B; | ');
        Observer.Expect('declaring E', 'ok | log=pre A/B;post A/B; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G4_18_TwoProcedures_B_vs_N()
    begin
        Twin10('G4', 'C18', 'B');
        Observer.Expect('twin N', 'ok | log=pre A/B;post A/B; | ');
        Observer.Expect('declaring B', 'ok | log=pre A/B;post A/B; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_19_LP_SA_X_vs_N()
    begin
        Twin10('G519', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_19_LP_SA_E_vs_N()
    begin
        Twin10('G519', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_19_LP_SA_B_vs_N()
    begin
        Twin10('G519', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_19_LP_SAR_X_vs_N()
    begin
        Twin10('G519', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_19_LP_SAR_E_vs_N()
    begin
        Twin10('G519', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_19_LP_SAR_B_vs_N()
    begin
        Twin10('G519', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b ( D:C C:CNo=2 C:CVal=b ) D:P C:PNo=1 C:PVal=a ( D:C C:CNo=1 C:CVal=a ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_20_LP_SA_X_vs_N()
    begin
        Twin10('G520', 'SA', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_20_LP_SA_E_vs_N()
    begin
        Twin10('G520', 'SA', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_20_LP_SA_B_vs_N()
    begin
        Twin10('G520', 'SA', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_20_LP_SAR_X_vs_N()
    begin
        Twin10('G520', 'SAR', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_20_LP_SAR_E_vs_N()
    begin
        Twin10('G520', 'SAR', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_20_LP_SAR_B_vs_N()
    begin
        Twin10('G520', 'SAR', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a ( D:T C:TNo=1 C:TVal=a D:T C:TNo=101 C:TVal=a ) D:P C:PNo=2 C:PVal=b ( D:T C:TNo=2 C:TVal=b D:T C:TNo=102 C:TVal=b ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21a_Filter_Key2_Descending_LastRow_Used_X_vs_N()
    begin
        Twin10('G521', 'S21aU', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21a_Filter_Key2_Descending_LastRow_Used_E_vs_N()
    begin
        Twin10('G521', 'S21aU', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21a_Filter_Key2_Descending_LastRow_Used_B_vs_N()
    begin
        Twin10('G521', 'S21aU', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21a_Filter_Key2_Descending_LastRow_Dropped_X_vs_N()
    begin
        Twin10('G521', 'S21aD', 'X');
        Observer.Expect('twin N', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring X', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21a_Filter_Key2_Descending_LastRow_Dropped_E_vs_N()
    begin
        Twin10('G521', 'S21aD', 'E');
        Observer.Expect('twin N', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring E', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21a_Filter_Key2_Descending_LastRow_Dropped_B_vs_N()
    begin
        Twin10('G521', 'S21aD', 'B');
        Observer.Expect('twin N', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring B', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21b_Filter_LastRow_Used_X_vs_N()
    begin
        Twin10('G521', 'S21bU', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b D:P C:PNo=3 C:PVal=c D:P C:PNo=6 C:PVal=f )  ref=6/Yes');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b D:P C:PNo=3 C:PVal=c D:P C:PNo=6 C:PVal=f )  ref=6/Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21b_Filter_LastRow_Used_E_vs_N()
    begin
        Twin10('G521', 'S21bU', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b D:P C:PNo=3 C:PVal=c D:P C:PNo=6 C:PVal=f )  ref=6/Yes');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b D:P C:PNo=3 C:PVal=c D:P C:PNo=6 C:PVal=f )  ref=6/Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21b_Filter_LastRow_Used_B_vs_N()
    begin
        Twin10('G521', 'S21bU', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b D:P C:PNo=3 C:PVal=c D:P C:PNo=6 C:PVal=f )  ref=6/Yes');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b D:P C:PNo=3 C:PVal=c D:P C:PNo=6 C:PVal=f )  ref=6/Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21c_Key2_Descending_Used_X_vs_N()
    begin
        Twin10('G521', 'S21cU', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=5 C:PVal=e D:P C:PNo=4 C:PVal=d D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=0/No');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=5 C:PVal=e D:P C:PNo=4 C:PVal=d D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=0/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21c_Key2_Descending_Used_E_vs_N()
    begin
        Twin10('G521', 'S21cU', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=5 C:PVal=e D:P C:PNo=4 C:PVal=d D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=0/No');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=5 C:PVal=e D:P C:PNo=4 C:PVal=d D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=0/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21c_Key2_Descending_Used_B_vs_N()
    begin
        Twin10('G521', 'S21cU', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=5 C:PVal=e D:P C:PNo=4 C:PVal=d D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=0/No');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=5 C:PVal=e D:P C:PNo=4 C:PVal=d D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=0/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21d_Key2_Descending_LastRow_Dropped_X_vs_N()
    begin
        Twin10('G521', 'S21dD', 'X');
        Observer.Expect('twin N', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring X', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21d_Key2_Descending_LastRow_Dropped_E_vs_N()
    begin
        Twin10('G521', 'S21dD', 'E');
        Observer.Expect('twin N', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring E', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_21d_Key2_Descending_LastRow_Dropped_B_vs_N()
    begin
        Twin10('G521', 'S21dD', 'B');
        Observer.Expect('twin N', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('declaring B', 'ok | log= | written=Yes xml=( D:P C:PNo=6 C:PVal=f D:P C:PNo=3 C:PVal=c D:P C:PNo=2 C:PVal=b D:P C:PNo=1 C:PVal=a )  ref=1/No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_22_PO_Run_X_vs_N()
    begin
        Twin10('G522', 'POR', 'X');
        Observer.Expect('twin N', 'ok | log=pre;left 3; | rows=3 ins=0');
        Observer.Expect('declaring X', 'ok | log=pre;left 3; | rows=3 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_22_PO_Run_E_vs_N()
    begin
        Twin10('G522', 'POR', 'E');
        Observer.Expect('twin N', 'ok | log=pre;left 3; | rows=3 ins=0');
        Observer.Expect('declaring E', 'ok | log=pre;left 3; | rows=3 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_22_PO_Run_B_vs_N()
    begin
        Twin10('G522', 'POR', 'B');
        Observer.Expect('twin N', 'ok | log=pre;left 3; | rows=3 ins=0');
        Observer.Expect('declaring B', 'ok | log=pre;left 3; | rows=3 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_23_PO_Run_X_vs_N()
    begin
        Twin10('G523', 'POR', 'X');
        Observer.Expect('twin N', 'ok | log=post;q 4d;q 5e;q 6f; | rows=6 ins=0');
        Observer.Expect('declaring X', 'ok | log=post;q 4d;q 5e;q 6f; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_23_PO_Run_E_vs_N()
    begin
        Twin10('G523', 'POR', 'E');
        Observer.Expect('twin N', 'ok | log=post;q 4d;q 5e;q 6f; | rows=6 ins=0');
        Observer.Expect('declaring E', 'ok | log=post;q 4d;q 5e;q 6f; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_23_PO_Run_B_vs_N()
    begin
        Twin10('G523', 'POR', 'B');
        Observer.Expect('twin N', 'ok | log=post;q 4d;q 5e;q 6f; | rows=6 ins=0');
        Observer.Expect('declaring B', 'ok | log=post;q 4d;q 5e;q 6f; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_24_PO_Run_X_vs_N()
    begin
        Twin10('G524', 'POR', 'X');
        Observer.Expect('twin N', 'ok | log=post;oninsert 7; | rows=6 ins=1');
        Observer.Expect('declaring X', 'ok | log=post;oninsert 7; | rows=6 ins=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_24_PO_Run_E_vs_N()
    begin
        Twin10('G524', 'POR', 'E');
        Observer.Expect('twin N', 'ok | log=post;oninsert 7; | rows=6 ins=1');
        Observer.Expect('declaring E', 'ok | log=post;oninsert 7; | rows=6 ins=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_24_PO_Run_B_vs_N()
    begin
        Twin10('G524', 'POR', 'B');
        Observer.Expect('twin N', 'ok | log=post;oninsert 7; | rows=6 ins=1');
        Observer.Expect('declaring B', 'ok | log=post;oninsert 7; | rows=6 ins=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure G5_25_PO_Run_X_vs_N()
    begin
        Twin10('G525', 'POR', 'X');
        Observer.Expect('twin N', 'ok | log=post;msg done; | rows=6 ins=0');
        Observer.Expect('declaring X', 'ok | log=post;msg done; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure G5_25_PO_Run_E_vs_N()
    begin
        Twin10('G525', 'POR', 'E');
        Observer.Expect('twin N', 'ok | log=post;msg done; | rows=6 ins=0');
        Observer.Expect('declaring E', 'ok | log=post;msg done; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure G5_25_PO_Run_B_vs_N()
    begin
        Twin10('G525', 'POR', 'B');
        Observer.Expect('twin N', 'ok | log=post;msg done; | rows=6 ins=0');
        Observer.Expect('declaring B', 'ok | log=post;msg done; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes,MsgH')]
    procedure G5_27_PO_Run_X_vs_N()
    begin
        Twin10('G527', 'POR', 'X');
        Observer.Expect('twin N', 'ok | log=pre;left 3;gui Yes;confirm Continue?;post;q 4d;q 5e;q 6f;oninsert 7;msg done; | rows=3 ins=1');
        Observer.Expect('declaring X', 'ok | log=pre;left 3;gui Yes;confirm Continue?;post;q 4d;q 5e;q 6f;oninsert 7;msg done; | rows=3 ins=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes,MsgH')]
    procedure G5_27_PO_Run_E_vs_N()
    begin
        Twin10('G527', 'POR', 'E');
        Observer.Expect('twin N', 'ok | log=pre;left 3;gui Yes;confirm Continue?;post;q 4d;q 5e;q 6f;oninsert 7;msg done; | rows=3 ins=1');
        Observer.Expect('declaring E', 'ok | log=pre;left 3;gui Yes;confirm Continue?;post;q 4d;q 5e;q 6f;oninsert 7;msg done; | rows=3 ins=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes,MsgH')]
    procedure G5_27_PO_Run_B_vs_N()
    begin
        Twin10('G527', 'POR', 'B');
        Observer.Expect('twin N', 'ok | log=pre;left 3;gui Yes;confirm Continue?;post;q 4d;q 5e;q 6f;oninsert 7;msg done; | rows=3 ins=1');
        Observer.Expect('declaring B', 'ok | log=pre;left 3;gui Yes;confirm Continue?;post;q 4d;q 5e;q 6f;oninsert 7;msg done; | rows=3 ins=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes')]
    procedure G5_26_PO_ConfirmYes_X_vs_N()
    begin
        Twin10('G526', 'POR', 'X');
        Observer.Expect('twin N', 'ok | log=pre;gui Yes;confirm Continue?;post; | rows=6 ins=0');
        Observer.Expect('declaring X', 'ok | log=pre;gui Yes;confirm Continue?;post; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes')]
    procedure G5_26_PO_ConfirmYes_E_vs_N()
    begin
        Twin10('G526', 'POR', 'E');
        Observer.Expect('twin N', 'ok | log=pre;gui Yes;confirm Continue?;post; | rows=6 ins=0');
        Observer.Expect('declaring E', 'ok | log=pre;gui Yes;confirm Continue?;post; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes')]
    procedure G5_26_PO_ConfirmYes_B_vs_N()
    begin
        Twin10('G526', 'POR', 'B');
        Observer.Expect('twin N', 'ok | log=pre;gui Yes;confirm Continue?;post; | rows=6 ins=0');
        Observer.Expect('declaring B', 'ok | log=pre;gui Yes;confirm Continue?;post; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfNo')]
    procedure G5_26_PO_ConfirmNo_X_vs_N()
    begin
        Twin10('G526', 'POR', 'X');
        Observer.Expect('twin N', 'ok | log=pre;gui Yes;confirm Continue?; | rows=6 ins=0');
        Observer.Expect('declaring X', 'ok | log=pre;gui Yes;confirm Continue?; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfNo')]
    procedure G5_26_PO_ConfirmNo_E_vs_N()
    begin
        Twin10('G526', 'POR', 'E');
        Observer.Expect('twin N', 'ok | log=pre;gui Yes;confirm Continue?; | rows=6 ins=0');
        Observer.Expect('declaring E', 'ok | log=pre;gui Yes;confirm Continue?; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfNo')]
    procedure G5_26_PO_ConfirmNo_B_vs_N()
    begin
        Twin10('G526', 'POR', 'B');
        Observer.Expect('twin N', 'ok | log=pre;gui Yes;confirm Continue?; | rows=6 ins=0');
        Observer.Expect('declaring B', 'ok | log=pre;gui Yes;confirm Continue?; | rows=6 ins=0');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_28_Disabled_SA_Used_X_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'X');
        Observer.Expect('twin N', 'ok | log=pre read=Yes;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre read=Yes;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_28_Disabled_SA_Used_E_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'E');
        Observer.Expect('twin N', 'ok | log=pre read=Yes;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre read=Yes;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_28_Disabled_SA_Used_B_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'B');
        Observer.Expect('twin N', 'ok | log=pre read=Yes;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre read=Yes;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_28_Disabled_PO_Run_X_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'X');
        Observer.Expect('twin N', 'ok | log=pre read=Yes;post read=Yes; | ');
        Observer.Expect('declaring X', 'ok | log=pre read=Yes;post read=Yes; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_28_Disabled_PO_Run_E_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'E');
        Observer.Expect('twin N', 'ok | log=pre read=Yes;post read=Yes; | ');
        Observer.Expect('declaring E', 'ok | log=pre read=Yes;post read=Yes; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G5_28_Disabled_PO_Run_B_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'B');
        Observer.Expect('twin N', 'ok | log=pre read=Yes;post read=Yes; | ');
        Observer.Expect('declaring B', 'ok | log=pre read=Yes;post read=Yes; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    // The Restrictive and NonRestrictive cells. On the Linux CI container the TestPermissions method attribute does not
    // change ReadPermission(): these cells read Yes there, the same as the Disabled cells. This is a Linux suspect
    // (issue 658, see testing/testpermissions/BaTpRestr.al), so no CI leg compiles them.
#if LTBA_TESTPERMISSIONS_PROBE
    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure G5_28_Restrictive_SA_Used_X_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'X');
        Observer.Expect('twin N', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure G5_28_Restrictive_SA_Used_E_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'E');
        Observer.Expect('twin N', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure G5_28_Restrictive_SA_Used_B_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'B');
        Observer.Expect('twin N', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure G5_28_Restrictive_PO_Run_X_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'X');
        Observer.Expect('twin N', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('declaring X', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure G5_28_Restrictive_PO_Run_E_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'E');
        Observer.Expect('twin N', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('declaring E', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure G5_28_Restrictive_PO_Run_B_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'B');
        Observer.Expect('twin N', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('declaring B', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure G5_28_NonRestrictive_SA_Used_X_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'X');
        Observer.Expect('twin N', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure G5_28_NonRestrictive_SA_Used_E_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'E');
        Observer.Expect('twin N', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure G5_28_NonRestrictive_SA_Used_B_vs_N()
    begin
        Twin10('G528LP', 'T28SA', 'B');
        Observer.Expect('twin N', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre read=No;rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure G5_28_NonRestrictive_PO_Run_X_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'X');
        Observer.Expect('twin N', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('declaring X', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure G5_28_NonRestrictive_PO_Run_E_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'E');
        Observer.Expect('twin N', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('declaring E', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure G5_28_NonRestrictive_PO_Run_B_vs_N()
    begin
        Twin10('G528PO', 'T28PO', 'B');
        Observer.Expect('twin N', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('declaring B', 'ok | log=pre read=No;post read=No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure G2_11_SAW_X_vs_N()
    begin
        Twin10('G211', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SAW_E_vs_N()
    begin
        Twin10('G211', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SAW_B_vs_N()
    begin
        Twin10('G211', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SARW_X_vs_N()
    begin
        Twin10('G211', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SARW_E_vs_N()
    begin
        Twin10('G211', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SARW_B_vs_N()
    begin
        Twin10('G211', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SAWF_X_vs_N()
    begin
        Twin10('G211', 'SAWF', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SAWF_E_vs_N()
    begin
        Twin10('G211', 'SAWF', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SAWF_B_vs_N()
    begin
        Twin10('G211', 'SAWF', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SARWF_X_vs_N()
    begin
        Twin10('G211', 'SARWF', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SARWF_E_vs_N()
    begin
        Twin10('G211', 'SARWF', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_SARWF_B_vs_N()
    begin
        Twin10('G211', 'SARWF', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=No wr=1:mod;10:ins; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_RN_RUNW_X_vs_N()
    begin
        Twin10('G211RN', 'RUNW', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | wr=1:mod;10:ins; | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=pre; | wr=1:mod;10:ins; | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_RN_RUNW_E_vs_N()
    begin
        Twin10('G211RN', 'RUNW', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | wr=1:mod;10:ins; | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=pre; | wr=1:mod;10:ins; | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_RN_RUNW_B_vs_N()
    begin
        Twin10('G211RN', 'RUNW', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | wr=1:mod;10:ins; | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=pre; | wr=1:mod;10:ins; | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_RN_RUNWF_X_vs_N()
    begin
        Twin10('G211RN', 'RUNWF', 'X');
        Observer.Expect('twin N', 'error Dialog own | log=pre; |  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'error Dialog own | log=pre; |  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_RN_RUNWF_E_vs_N()
    begin
        Twin10('G211RN', 'RUNWF', 'E');
        Observer.Expect('twin N', 'error Dialog own | log=pre; |  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'error Dialog own | log=pre; |  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11_RN_RUNWF_B_vs_N()
    begin
        Twin10('G211RN', 'RUNWF', 'B');
        Observer.Expect('twin N', 'error Dialog own | log=pre; |  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'error Dialog own | log=pre; |  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SAW_X_vs_N()
    begin
        Twin10('G211a', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring X', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SAW_E_vs_N()
    begin
        Twin10('G211a', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring E', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SAW_B_vs_N()
    begin
        Twin10('G211a', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring B', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SARW_X_vs_N()
    begin
        Twin10('G211a', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring X', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SARW_E_vs_N()
    begin
        Twin10('G211a', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring E', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SARW_B_vs_N()
    begin
        Twin10('G211a', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring B', 'ok | log=pre;committed; | ret=Yes wr=1:mod;2:2;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SAWF_X_vs_N()
    begin
        Twin10('G211a', 'SAWF', 'X');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring X', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SAWF_E_vs_N()
    begin
        Twin10('G211a', 'SAWF', 'E');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring E', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SAWF_B_vs_N()
    begin
        Twin10('G211a', 'SAWF', 'B');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring B', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SARWF_X_vs_N()
    begin
        Twin10('G211a', 'SARWF', 'X');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring X', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SARWF_E_vs_N()
    begin
        Twin10('G211a', 'SARWF', 'E');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring E', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11a_SARWF_B_vs_N()
    begin
        Twin10('G211a', 'SARWF', 'B');
        Observer.Expect('twin N', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('declaring B', 'ok | log=pre;committed; | ret=No wr=1:mod;2:2;10:ins; xml= | after=1:1;2:2;10:ins;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b1_CodeunitCall_SAW_X_vs_N()
    begin
        Twin10('G211b1', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b1_CodeunitCall_SAW_E_vs_N()
    begin
        Twin10('G211b1', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b1_CodeunitCall_SAW_B_vs_N()
    begin
        Twin10('G211b1', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b1_CodeunitCall_SARW_X_vs_N()
    begin
        Twin10('G211b1', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b1_CodeunitCall_SARW_E_vs_N()
    begin
        Twin10('G211b1', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b1_CodeunitCall_SARW_B_vs_N()
    begin
        Twin10('G211b1', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post;worker; | ret=Yes wr=1:1;2:2;30:cu; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b2_Read_SAW_X_vs_N()
    begin
        Twin10('G211b2', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b2_Read_SAW_E_vs_N()
    begin
        Twin10('G211b2', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b2_Read_SAW_B_vs_N()
    begin
        Twin10('G211b2', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b2_Read_SARW_X_vs_N()
    begin
        Twin10('G211b2', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b2_Read_SARW_E_vs_N()
    begin
        Twin10('G211b2', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b2_Read_SARW_B_vs_N()
    begin
        Twin10('G211b2', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post;read 3; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b3_Write_SAW_X_vs_N()
    begin
        Twin10('G211b3', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b3_Write_SAW_E_vs_N()
    begin
        Twin10('G211b3', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b3_Write_SAW_B_vs_N()
    begin
        Twin10('G211b3', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b3_Write_SARW_X_vs_N()
    begin
        Twin10('G211b3', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b3_Write_SARW_E_vs_N()
    begin
        Twin10('G211b3', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b3_Write_SARW_B_vs_N()
    begin
        Twin10('G211b3', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post; | ret=Yes wr=1:mod;10:ins; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b4_Error_SAW_X_vs_N()
    begin
        Twin10('G211b4', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b4_Error_SAW_E_vs_N()
    begin
        Twin10('G211b4', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b4_Error_SAW_B_vs_N()
    begin
        Twin10('G211b4', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b4_Error_SARW_X_vs_N()
    begin
        Twin10('G211b4', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b4_Error_SARW_E_vs_N()
    begin
        Twin10('G211b4', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11b4_Error_SARW_B_vs_N()
    begin
        Twin10('G211b4', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=post; | ret=No wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11c_SAW_X_vs_N()
    begin
        Twin10('G211c', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11c_SAW_E_vs_N()
    begin
        Twin10('G211c', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11c_SAW_B_vs_N()
    begin
        Twin10('G211c', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11c_SARW_X_vs_N()
    begin
        Twin10('G211c', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11c_SARW_E_vs_N()
    begin
        Twin10('G211c', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11c_SARW_B_vs_N()
    begin
        Twin10('G211c', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=pre; | ret=Yes wr=1:1;2:2; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHN,ReqHX')]
    procedure G2_11c_RUNREQ_X_vs_N()
    begin
        Twin10('G211c', 'RUNREQ', 'X');
        Observer.Expect('twin N', 'ok | log=open;read 3;worker;assist;read 3;worker;close;read 3;worker; | wr=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close; | after=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close;');
        Observer.Expect('declaring X', 'ok | log=open;read 3;worker;assist;read 3;worker;close;read 3;worker; | wr=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close; | after=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHN,ReqHE')]
    procedure G2_11c_RUNREQ_E_vs_N()
    begin
        Twin10('G211c', 'RUNREQ', 'E');
        Observer.Expect('twin N', 'ok | log=open;read 3;worker;assist;read 3;worker;close;read 3;worker; | wr=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close; | after=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close;');
        Observer.Expect('declaring E', 'ok | log=open;read 3;worker;assist;read 3;worker;close;read 3;worker; | wr=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close; | after=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHN,ReqHB')]
    procedure G2_11c_RUNREQ_B_vs_N()
    begin
        Twin10('G211c', 'RUNREQ', 'B');
        Observer.Expect('twin N', 'ok | log=open;read 3;worker;assist;read 3;worker;close;read 3;worker; | wr=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close; | after=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close;');
        Observer.Expect('declaring B', 'ok | log=open;read 3;worker;assist;read 3;worker;close;read 3;worker; | wr=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close; | after=1:mod;10:ins;30:cu;31:cu;32:cu;90:open;91:close;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SAW_X_vs_N()
    begin
        Twin10('G211d', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SAW_E_vs_N()
    begin
        Twin10('G211d', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SAW_B_vs_N()
    begin
        Twin10('G211d', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SARW_X_vs_N()
    begin
        Twin10('G211d', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SARW_E_vs_N()
    begin
        Twin10('G211d', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SARW_B_vs_N()
    begin
        Twin10('G211d', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=extpre;worker;read 3; | ret=Yes wr=1:1;2:2;30:cu;50:ext; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SAWF_X_vs_N()
    begin
        Twin10('G211d', 'SAWF', 'X');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=No wr=1:1;2:2;30:cu;50:ext; xml= | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=extpre;worker;read 3; | ret=No wr=1:1;2:2;30:cu;50:ext; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SAWF_E_vs_N()
    begin
        Twin10('G211d', 'SAWF', 'E');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=No wr=1:1;2:2;30:cu;50:ext; xml= | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=extpre;worker;read 3; | ret=No wr=1:1;2:2;30:cu;50:ext; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11d_SAWF_B_vs_N()
    begin
        Twin10('G211d', 'SAWF', 'B');
        Observer.Expect('twin N', 'ok | log=extpre;worker;read 3; | ret=No wr=1:1;2:2;30:cu;50:ext; xml= | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=extpre;worker;read 3; | ret=No wr=1:1;2:2;30:cu;50:ext; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SAW_X_vs_N()
    begin
        Twin10('G211e', 'SAW', 'X');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SAW_E_vs_N()
    begin
        Twin10('G211e', 'SAW', 'E');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SAW_B_vs_N()
    begin
        Twin10('G211e', 'SAW', 'B');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SARW_X_vs_N()
    begin
        Twin10('G211e', 'SARW', 'X');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SARW_E_vs_N()
    begin
        Twin10('G211e', 'SARW', 'E');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SARW_B_vs_N()
    begin
        Twin10('G211e', 'SARW', 'B');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=Yes wr=1:post;2:2;11:pre;101:rec;102:rec; xml=( D:P C:PNo=1 C:PVal=a D:P C:PNo=2 C:PVal=b )  | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SAWF_X_vs_N()
    begin
        Twin10('G211e', 'SAWF', 'X');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SAWF_E_vs_N()
    begin
        Twin10('G211e', 'SAWF', 'E');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SAWF_B_vs_N()
    begin
        Twin10('G211e', 'SAWF', 'B');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SARWF_X_vs_N()
    begin
        Twin10('G211e', 'SARWF', 'X');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('declaring X', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SARWF_E_vs_N()
    begin
        Twin10('G211e', 'SARWF', 'E');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('declaring E', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G2_11e_SARWF_B_vs_N()
    begin
        Twin10('G211e', 'SARWF', 'B');
        Observer.Expect('twin N', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('declaring B', 'ok | log=predi;read 3;rec 1;read 3;rec 2;read 3;postdi;read 3; | ret=No wr=1:post;2:2;11:pre;101:rec;102:rec; xml= | after=1:1;2:2;');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;
}
