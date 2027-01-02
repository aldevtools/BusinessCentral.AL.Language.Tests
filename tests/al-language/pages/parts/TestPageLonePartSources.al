// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/devenv-page-part-object (a part without SubPageLink)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the objects of TestPageLonePartSourcesPages.al; BC versions: 27.5+
//
// Area: what a part without a link to a field of its host shows, and which page code of it runs, when the host shows no row (its table is
// empty, or a filter of the test takes its row) and, to compare, on a host with a row: a ListPart and a CardPart without a link, one with
// a constant link, one with a SubPageView, and both in the FactBoxes, under a Card, a Document, a ListPlus and a List.
// An answer is, for each step, what the move gave, the value of the part's field and, for a traced part, its log; then the host rows after Close.
// Result: a part without SubPageLink reads and shows its own rows whether the host shows a row or not, with the same page code as on a host
// with a row; a filter on the host that takes its row reads the part once more. A part with any SubPageLink, a constant one too, shows
// nothing there and every move answers false.
codeunit 87929 "TP Lone Part2 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP Lone Part2 Log";
        FilterHost: Boolean;

    local procedure Initialize(WithHostRow: Boolean; NewFilterHost: Boolean)
    var
        Host: Record "TP Lone Part2 Host";
        Line: Record "TP Lone Part2 Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        if WithHostRow then begin
            Host."No." := 'H1';
            Host.Insert();
        end;
        InsertLine('A1', 'A');
        InsertLine('B2', 'B');
        InsertLine('B3', 'B');
        InsertLine('C4', 'A');
        InsertLine('D5', '');
        InsertLine('D6', '');
        InsertLine('H7', 'H1');
        FilterHost := NewFilterHost;
        Log.Take('');
    end;

    local procedure InsertLine(LineNo: Code[10]; LineKind: Code[10])
    var
        Line: Record "TP Lone Part2 Line";
    begin
        Line."No." := LineNo;
        Line.Kind := LineKind;
        Line.Insert();
    end;

    local procedure HostRows(): Text
    var
        Host: Record "TP Lone Part2 Host";
    begin
        exit('hosts=' + Format(Host.Count()));
    end;

    local procedure CardTempLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Card Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TempLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TempLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TempLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TempLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TempLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TempLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TempLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardFindLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Card Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FindLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FindLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FindLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FindLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FindLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FindLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FindLines.LineNo.Value() + '[' + Log.Take('Find Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Find Lines') + '] ' + HostRows();
    end;

    local procedure CardHostLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Card Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.HostLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.HostLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.HostLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.HostLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.HostLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.HostLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.HostLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardFieldLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Card Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FieldLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FieldLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FieldLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FieldLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FieldLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FieldLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FieldLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardTracedConst(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Card Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedConst.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedConst.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedConst.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedConst.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedConst.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedConst.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedConst.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure CardTracedField(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Card Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedField.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedField.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedField.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedField.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedField.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedField.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedField.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure DocumentTempLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Document Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TempLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TempLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TempLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TempLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TempLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TempLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TempLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentFindLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Document Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FindLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FindLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FindLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FindLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FindLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FindLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FindLines.LineNo.Value() + '[' + Log.Take('Find Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Find Lines') + '] ' + HostRows();
    end;

    local procedure DocumentHostLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Document Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.HostLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.HostLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.HostLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.HostLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.HostLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.HostLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.HostLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentFieldLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Document Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FieldLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FieldLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FieldLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FieldLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FieldLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FieldLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FieldLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentTracedConst(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Document Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedConst.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedConst.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedConst.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedConst.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedConst.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedConst.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedConst.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure DocumentTracedField(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 Document Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedField.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedField.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedField.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedField.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedField.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedField.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedField.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure ListPlusTempLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 ListPlus Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TempLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TempLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TempLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TempLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TempLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TempLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TempLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusFindLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 ListPlus Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FindLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FindLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FindLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FindLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FindLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FindLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FindLines.LineNo.Value() + '[' + Log.Take('Find Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Find Lines') + '] ' + HostRows();
    end;

    local procedure ListPlusHostLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 ListPlus Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.HostLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.HostLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.HostLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.HostLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.HostLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.HostLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.HostLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusFieldLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 ListPlus Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FieldLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FieldLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FieldLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FieldLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FieldLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FieldLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FieldLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusTracedConst(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 ListPlus Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedConst.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedConst.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedConst.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedConst.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedConst.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedConst.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedConst.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure ListPlusTracedField(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 ListPlus Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedField.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedField.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedField.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedField.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedField.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedField.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedField.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure ListTempLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 List Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TempLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TempLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TempLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TempLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TempLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TempLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TempLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListFindLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 List Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FindLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FindLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FindLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FindLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FindLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FindLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FindLines.LineNo.Value() + '[' + Log.Take('Find Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Find Lines') + '] ' + HostRows();
    end;

    local procedure ListHostLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 List Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.HostLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.HostLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.HostLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.HostLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.HostLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.HostLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.HostLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListFieldLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 List Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FieldLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FieldLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FieldLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FieldLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FieldLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FieldLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FieldLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListTracedConst(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 List Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedConst.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedConst.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedConst.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedConst.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedConst.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedConst.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedConst.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure ListTracedField(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 List Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedField.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedField.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedField.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedField.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedField.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedField.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedField.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure TracedCardTempLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 TracedCard Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TempLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TempLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TempLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TempLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TempLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TempLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TempLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure TracedCardFindLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 TracedCard Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FindLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FindLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FindLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FindLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FindLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FindLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FindLines.LineNo.Value() + '[' + Log.Take('Find Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Find Lines') + '] ' + HostRows();
    end;

    local procedure TracedCardHostLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 TracedCard Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.HostLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.HostLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.HostLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.HostLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.HostLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.HostLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.HostLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure TracedCardFieldLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 TracedCard Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.FieldLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FieldLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FieldLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FieldLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FieldLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FieldLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FieldLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure TracedCardTracedConst(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 TracedCard Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedConst.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedConst.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedConst.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedConst.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedConst.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedConst.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedConst.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure TracedCardTracedField(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part2 TracedCard Host";
        Step: Text;
    begin
        case Opens of
            'OpenView':
                Pg.OpenView();
            'OpenEdit':
                Pg.OpenEdit();
        end;
        if FilterHost then
            Pg.Filter.SetFilter("No.", 'X');
        foreach Step in Steps.Split(' ') do begin
            case Step of
                'F':
                    Result += Format(Pg.TracedField.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedField.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedField.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedField.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedField.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedField.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedField.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    [Test]
    procedure Card_TempLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', CardTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=0', CardTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', CardTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', CardTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', CardTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', CardTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', CardTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', CardTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', CardTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', CardTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B3 hosts=1', CardTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TempLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', CardTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', CardFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=0', CardFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=0', CardFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=0', CardFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', CardFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=0', CardFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', CardFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', CardFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=1', CardFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=1', CardFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', CardFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=1', CardFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', CardFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FindLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', CardFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', CardHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', CardHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', CardHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', CardHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', CardHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', CardHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', CardHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', CardHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:H1 false:H1 hosts=1', CardHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', CardHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', CardHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 true: hosts=1', CardHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H1 hosts=1', CardHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_HostLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', CardHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', CardFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', CardFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', CardFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', CardFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', CardFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', CardFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', CardFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', CardFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', CardFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', CardFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', CardFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', CardFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7 hosts=1', CardFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FieldLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7 false:H7 false:H7 false:H7 true:H7 false:H7 hosts=1', CardFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', CardTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', CardTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', CardTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', CardTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', CardTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', CardTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', CardTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', CardTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', CardTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', CardTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', CardTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', CardTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', CardTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedConst_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] true:B3[GetB3;GetB3;CurrB3;] false:B3[] false:B3[] true:B3[] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', CardTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', CardTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', CardTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', CardTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', CardTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', CardTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', CardTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', CardTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', CardTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', CardTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', CardTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', CardTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', CardTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', CardTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedField_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] false:H7[] false:H7[] false:H7[] true:H7[] false:H7[] close[] hosts=1', CardTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', DocumentTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=0', DocumentTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', DocumentTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', DocumentTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', DocumentTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', DocumentTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', DocumentTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', DocumentTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', DocumentTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', DocumentTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B3 hosts=1', DocumentTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TempLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', DocumentTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', DocumentFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=0', DocumentFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=0', DocumentFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=0', DocumentFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', DocumentFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=0', DocumentFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', DocumentFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', DocumentFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=1', DocumentFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=1', DocumentFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', DocumentFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=1', DocumentFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', DocumentFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FindLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', DocumentFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', DocumentHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', DocumentHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', DocumentHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', DocumentHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', DocumentHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', DocumentHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', DocumentHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', DocumentHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:H1 false:H1 hosts=1', DocumentHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', DocumentHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', DocumentHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 true: hosts=1', DocumentHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H1 hosts=1', DocumentHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_HostLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', DocumentHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', DocumentFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', DocumentFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', DocumentFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', DocumentFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', DocumentFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', DocumentFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', DocumentFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', DocumentFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', DocumentFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', DocumentFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', DocumentFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', DocumentFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7 hosts=1', DocumentFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FieldLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7 false:H7 false:H7 false:H7 true:H7 false:H7 hosts=1', DocumentFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', DocumentTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', DocumentTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', DocumentTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', DocumentTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', DocumentTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', DocumentTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', DocumentTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', DocumentTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', DocumentTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', DocumentTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', DocumentTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', DocumentTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', DocumentTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedConst_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] true:B3[GetB3;GetB3;CurrB3;] false:B3[] false:B3[] true:B3[] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', DocumentTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', DocumentTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', DocumentTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', DocumentTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', DocumentTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', DocumentTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', DocumentTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', DocumentTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', DocumentTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', DocumentTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', DocumentTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', DocumentTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', DocumentTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', DocumentTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedField_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] false:H7[] false:H7[] false:H7[] true:H7[] false:H7[] close[] hosts=1', DocumentTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', ListPlusTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=0', ListPlusTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', ListPlusTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListPlusTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', ListPlusTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', ListPlusTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', ListPlusTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', ListPlusTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListPlusTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListPlusTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B3 hosts=1', ListPlusTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TempLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', ListPlusTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', ListPlusFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=0', ListPlusFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=0', ListPlusFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=0', ListPlusFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', ListPlusFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=0', ListPlusFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', ListPlusFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', ListPlusFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=1', ListPlusFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=1', ListPlusFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', ListPlusFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=1', ListPlusFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', ListPlusFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FindLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', ListPlusFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListPlusHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', ListPlusHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListPlusHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', ListPlusHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListPlusHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListPlusHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', ListPlusHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', ListPlusHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:H1 false:H1 hosts=1', ListPlusHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', ListPlusHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', ListPlusHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 true: hosts=1', ListPlusHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H1 hosts=1', ListPlusHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_HostLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', ListPlusHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListPlusFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', ListPlusFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListPlusFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', ListPlusFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListPlusFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListPlusFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', ListPlusFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', ListPlusFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', ListPlusFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', ListPlusFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', ListPlusFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', ListPlusFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7 hosts=1', ListPlusFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FieldLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7 false:H7 false:H7 false:H7 true:H7 false:H7 hosts=1', ListPlusFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', ListPlusTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', ListPlusTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', ListPlusTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', ListPlusTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', ListPlusTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', ListPlusTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', ListPlusTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', ListPlusTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', ListPlusTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', ListPlusTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', ListPlusTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', ListPlusTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', ListPlusTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedConst_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] true:B3[GetB3;GetB3;CurrB3;] false:B3[] false:B3[] true:B3[] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', ListPlusTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', ListPlusTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', ListPlusTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', ListPlusTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', ListPlusTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', ListPlusTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', ListPlusTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', ListPlusTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', ListPlusTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', ListPlusTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', ListPlusTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', ListPlusTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', ListPlusTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', ListPlusTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedField_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] false:H7[] false:H7[] false:H7[] true:H7[] false:H7[] close[] hosts=1', ListPlusTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TempLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', ListTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TempLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=0', ListTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TempLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', ListTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TempLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TempLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=1', ListTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TempLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TempLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TempLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', ListTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TempLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', ListTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TempLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TempLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=2', ListTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TempLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=2', ListTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TempLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B3 hosts=1', ListTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TempLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', ListTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FindLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', ListFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FindLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=0', ListFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FindLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=0', ListFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FindLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=0', ListFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FindLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', ListFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FindLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=1', ListFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FindLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', ListFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FindLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', ListFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FindLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=1', ListFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FindLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=1', ListFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FindLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=2', ListFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FindLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=2', ListFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FindLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', ListFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FindLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', ListFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_HostLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_HostLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', ListHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_HostLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_HostLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', ListHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_HostLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=1', ListHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_HostLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true: true: hosts=1', ListHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_HostLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', ListHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_HostLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', ListHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_HostLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:H1 false:H1 hosts=1', ListHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_HostLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', ListHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_HostLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=2', ListHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_HostLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 true:X hosts=2', ListHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_HostLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H1 hosts=1', ListHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_HostLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', ListHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', ListFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', ListFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('D5 hosts=1', ListFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:D5 true:D6 hosts=1', ListFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', ListFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', ListFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', ListFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', ListFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=2', ListFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=2', ListFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7 hosts=1', ListFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FieldLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7 false:H7 false:H7 false:H7 true:H7 false:H7 hosts=1', ListFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', ListTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', ListTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', ListTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', ListTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetD5;GetD6;GetD5;GetD5;CurrD5;GetD5;GetD6;GetD5;GetD5;CurrD5;] close[] hosts=1', ListTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetD5;GetD6;GetD5;GetD5;CurrD5;GetD5;GetD6;GetD5;GetD5;CurrD5;] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', ListTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', ListTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', ListTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', ListTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', ListTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;GetD6;GetD5;GetD6;GetD6;CurrD6;New;Curr;New;Curr;New;Curr;] close[] hosts=2', ListTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;GetD6;GetD5;GetD6;GetD6;CurrD6;New;Curr;New;Curr;New;Curr;] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=2', ListTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', ListTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedConst_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] true:B3[GetB3;GetB3;CurrB3;] false:B3[] false:B3[] true:B3[] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', ListTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedField_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', ListTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedField_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', ListTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedField_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', ListTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedField_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', ListTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedField_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('D5[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetD5;GetD6;GetD5;GetD5;CurrD5;GetD5;GetD6;GetD5;GetD5;CurrD5;] close[] hosts=1', ListTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedField_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:D5[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetD5;GetD6;GetD5;GetD5;CurrD5;GetD5;GetD6;GetD5;GetD5;CurrD5;] true:D6[GetD6;GetD6;CurrD6;] close[] hosts=1', ListTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedField_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', ListTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedField_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', ListTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedField_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', ListTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedField_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', ListTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedField_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;GetD6;GetD5;GetD6;GetD6;CurrD6;New;Curr;New;Curr;New;Curr;] close[] hosts=2', ListTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedField_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;GetD6;GetD5;GetD6;GetD6;CurrD6;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=2', ListTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedField_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', ListTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedField_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] false:H7[] false:H7[] false:H7[] true:H7[] false:H7[] close[] hosts=1', ListTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', TracedCardTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=0', TracedCardTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', TracedCardTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', TracedCardTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B3 hosts=0', TracedCardTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', TracedCardTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', TracedCardTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', TracedCardTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', TracedCardTempLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', TracedCardTempLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', TracedCardTempLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', TracedCardTempLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B3 hosts=1', TracedCardTempLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TempLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 false:B3 true:B3 true:B2 hosts=1', TracedCardTempLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', TracedCardFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=0', TracedCardFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=0', TracedCardFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=0', TracedCardFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=0', TracedCardFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=0', TracedCardFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', TracedCardFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', TracedCardFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:C4[] close[GetC4;] hosts=1', TracedCardFindLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F-B2;GetB2;N1B3;GetB3;N1B3;] true:B2[] true:B3[] close[] hosts=1', TracedCardFindLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', TracedCardFindLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] close[GetB2;] hosts=1', TracedCardFindLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] close[] hosts=1', TracedCardFindLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FindLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[F=><A1;GetA1;N1B2;GetB2;N1B3;GetB3;N1C4;GetC4;N1D5;GetD5;N1D6;GetD6;N1H7;GetH7;N1H7;GetA1;N-1A1;] true:B2[] true:B3[] true:C4[] true:H7[] true:D6[] close[GetD6;] hosts=1', TracedCardFindLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', TracedCardHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', TracedCardHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', TracedCardHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', TracedCardHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', TracedCardHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', TracedCardHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', TracedCardHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', TracedCardHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:H1 false:H1 hosts=1', TracedCardHostLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', TracedCardHostLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('H1 hosts=1', TracedCardHostLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:H1 true: hosts=1', TracedCardHostLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H1 hosts=1', TracedCardHostLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_HostLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H1 false:H1 false:H1 false:H1 true:H1 false:H1 hosts=1', TracedCardHostLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', TracedCardFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', TracedCardFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', TracedCardFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', TracedCardFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', TracedCardFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', TracedCardFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', TracedCardFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', TracedCardFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', TracedCardFieldLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', TracedCardFieldLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', TracedCardFieldLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', TracedCardFieldLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7 hosts=1', TracedCardFieldLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_FieldLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7 false:H7 false:H7 false:H7 true:H7 false:H7 hosts=1', TracedCardFieldLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', TracedCardTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', TracedCardTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', TracedCardTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', TracedCardTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', TracedCardTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', TracedCardTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', TracedCardTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', TracedCardTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', TracedCardTracedConst('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', TracedCardTracedConst('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', TracedCardTracedConst('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', TracedCardTracedConst('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', TracedCardTracedConst('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedConst_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] true:B3[GetB3;GetB3;CurrB3;] false:B3[] false:B3[] true:B3[] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', TracedCardTracedConst('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;] close[] hosts=0', TracedCardTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=0', TracedCardTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;] false:[] close[] hosts=0', TracedCardTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=0', TracedCardTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=0', TracedCardTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false:[Open;Open;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=0', TracedCardTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] close[] hosts=1', TracedCardTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] false:[] false:[] false:[] false:[] close[] hosts=1', TracedCardTracedField('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;] false:[] close[] hosts=1', TracedCardTracedField('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;] false:[] false:[] close[] hosts=1', TracedCardTracedField('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] close[] hosts=1', TracedCardTracedField('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false:[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;New;Curr;] false:[] close[] hosts=1', TracedCardTracedField('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] close[] hosts=1', TracedCardTracedField('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure TracedCard_TracedField_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:H7[Open;Open;GetB2;GetB3;GetB2;GetB2;CurrB2;GetH7;GetH7;CurrH7;] false:H7[] false:H7[] false:H7[] true:H7[] false:H7[] close[] hosts=1', TracedCardTracedField('OpenView', 'F N N N L P'), 'the part');
    end;
}
