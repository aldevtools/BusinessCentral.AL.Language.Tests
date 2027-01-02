// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/devenv-page-part-object (a part without SubPageLink)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the objects of TestPageLonePartPages.al; BC versions: 27.5+
//
// Area: what a part without a link to a field of its host shows, and which page code of it runs, when the host shows no row (its table is
// empty, or a filter of the test takes its row) and, to compare, on a host with a row: a ListPart and a CardPart without a link, one with
// a constant link, one with a SubPageView, and both in the FactBoxes, under a Card, a Document, a ListPlus and a List.
// An answer is, for each step, what the move gave, the value of the part's field and, for a traced part, its log; then the host rows after Close.
// Result: a part without SubPageLink reads and shows its own rows whether the host shows a row or not, with the same page code as on a host
// with a row; a filter on the host that takes its row reads the part once more. A part with any SubPageLink, a constant one too, shows
// nothing there and every move answers false.
codeunit 87907 "TP Lone Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP Lone Part Log";
        FilterHost: Boolean;

    local procedure Initialize(WithHostRow: Boolean; NewFilterHost: Boolean)
    var
        Host: Record "TP Lone Part Host";
        Line: Record "TP Lone Part Line";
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
        FilterHost := NewFilterHost;
        Log.Take('');
    end;

    local procedure InsertLine(LineNo: Code[10]; LineKind: Code[10])
    var
        Line: Record "TP Lone Part Line";
    begin
        Line."No." := LineNo;
        Line.Kind := LineKind;
        Line.Insert();
    end;

    local procedure HostRows(): Text
    var
        Host: Record "TP Lone Part Host";
    begin
        exit('hosts=' + Format(Host.Count()));
    end;

    local procedure CardLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.Lines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Lines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Lines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Lines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Lines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Lines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Lines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.Box.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Box.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Box.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Box.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Box.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Box.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Box.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardTracedLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.TracedLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedLines.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure CardTracedBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.TracedBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedBox.LineNo.Value() + '[' + Log.Take('Traced Box') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Box') + '] ' + HostRows();
    end;

    local procedure CardConstLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.ConstLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ConstLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ConstLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ConstLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ConstLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ConstLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ConstLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardViewLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.ViewLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ViewLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ViewLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ViewLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ViewLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ViewLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ViewLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardFactBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.FactBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactBox.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure CardFactLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Card Host";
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
                    Result += Format(Pg.FactLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.Lines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Lines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Lines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Lines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Lines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Lines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Lines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.Box.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Box.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Box.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Box.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Box.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Box.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Box.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentTracedLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.TracedLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedLines.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure DocumentTracedBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.TracedBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedBox.LineNo.Value() + '[' + Log.Take('Traced Box') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Box') + '] ' + HostRows();
    end;

    local procedure DocumentConstLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.ConstLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ConstLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ConstLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ConstLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ConstLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ConstLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ConstLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentViewLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.ViewLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ViewLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ViewLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ViewLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ViewLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ViewLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ViewLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentFactBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.FactBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactBox.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure DocumentFactLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part Document Host";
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
                    Result += Format(Pg.FactLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.Lines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Lines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Lines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Lines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Lines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Lines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Lines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.Box.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Box.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Box.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Box.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Box.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Box.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Box.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusTracedLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.TracedLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedLines.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure ListPlusTracedBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.TracedBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedBox.LineNo.Value() + '[' + Log.Take('Traced Box') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Box') + '] ' + HostRows();
    end;

    local procedure ListPlusConstLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.ConstLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ConstLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ConstLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ConstLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ConstLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ConstLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ConstLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusViewLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.ViewLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ViewLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ViewLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ViewLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ViewLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ViewLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ViewLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusFactBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.FactBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactBox.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListPlusFactLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part ListPlus Host";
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
                    Result += Format(Pg.FactLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.Lines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Lines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Lines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Lines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Lines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Lines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Lines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.Box.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.Box.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.Box.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.Box.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.Box.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.Box.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.Box.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListTracedLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.TracedLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedLines.LineNo.Value() + '[' + Log.Take('Traced Lines') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Lines') + '] ' + HostRows();
    end;

    local procedure ListTracedBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.TracedBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.TracedBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.TracedBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.TracedBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.TracedBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.TracedBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.TracedBox.LineNo.Value() + '[' + Log.Take('Traced Box') + ']' + ' ';
        end;
        Pg.Close();
        Result += 'close[' + Log.Take('Traced Box') + '] ' + HostRows();
    end;

    local procedure ListConstLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.ConstLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ConstLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ConstLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ConstLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ConstLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ConstLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ConstLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListViewLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.ViewLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.ViewLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.ViewLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.ViewLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.ViewLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.ViewLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.ViewLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListFactBox(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.FactBox.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactBox.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactBox.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactBox.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactBox.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactBox.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactBox.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    local procedure ListFactLines(Opens: Text; Steps: Text) Result: Text
    var
        Pg: TestPage "TP Lone Part List Host";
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
                    Result += Format(Pg.FactLines.First(), 0, 9) + ':';
                'N':
                    Result += Format(Pg.FactLines.Next(), 0, 9) + ':';
                'L':
                    Result += Format(Pg.FactLines.Last(), 0, 9) + ':';
                'P':
                    Result += Format(Pg.FactLines.Previous(), 0, 9) + ':';
                'K':
                    Result += Format(Pg.FactLines.GoToKey('B3'), 0, 9) + ':';
                'S':
                    Pg.FactLines.Filter.SetFilter("No.", 'B*');
            end;
            Result += Pg.FactLines.LineNo.Value() + ' ';
        end;
        Pg.Close();
        Result += HostRows();
    end;

    [Test]
    procedure Card_Lines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_Lines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', CardLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_Lines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', CardLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_Lines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', CardLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_Lines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_Lines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', CardLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_Lines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_Lines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', CardLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_Lines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', CardLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_Lines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', CardLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_Lines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_Lines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', CardLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_Lines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', CardLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_Lines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', CardLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_Box_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_Box_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', CardBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_Box_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', CardBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_Box_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', CardBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_Box_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_Box_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', CardBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_Box_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_Box_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', CardBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_Box_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', CardBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_Box_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', CardBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_Box_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_Box_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', CardBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_Box_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', CardBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_Box_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', CardBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=0', CardTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', CardTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=0', CardTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', CardTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=0', CardTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=0', CardTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', CardTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', CardTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=1', CardTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', CardTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', CardTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', CardTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', CardTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', CardTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=0', CardTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=0', CardTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=0', CardTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=0', CardTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=0', CardTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=0', CardTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=1', CardTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', CardTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=1', CardTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=1', CardTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=1', CardTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=1', CardTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=1', CardTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_TracedBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', CardTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', CardConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', CardConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', CardConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', CardConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', CardConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', CardConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', CardConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', CardConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', CardConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', CardConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', CardConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', CardConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', CardConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_ConstLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', CardConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=0', CardViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=0', CardViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', CardViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', CardViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=0', CardViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 hosts=0', CardViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=1', CardViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', CardViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', CardViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', CardViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=1', CardViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 hosts=1', CardViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', CardViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_ViewLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', CardViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', CardFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', CardFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', CardFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', CardFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', CardFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', CardFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', CardFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', CardFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', CardFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', CardFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', CardFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', CardFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', CardFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', CardFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', CardFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', CardFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', CardFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', CardFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', CardFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', CardFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', CardFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Card_FactLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', CardFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_Lines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_Lines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', DocumentLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_Lines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', DocumentLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_Lines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', DocumentLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_Lines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_Lines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', DocumentLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_Lines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_Lines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', DocumentLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_Lines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', DocumentLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_Lines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', DocumentLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_Lines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_Lines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', DocumentLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_Lines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', DocumentLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_Lines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', DocumentLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_Box_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_Box_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', DocumentBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_Box_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', DocumentBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_Box_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', DocumentBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_Box_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_Box_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', DocumentBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_Box_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_Box_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', DocumentBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_Box_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', DocumentBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_Box_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', DocumentBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_Box_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_Box_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', DocumentBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_Box_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', DocumentBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_Box_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', DocumentBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=0', DocumentTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', DocumentTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=0', DocumentTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', DocumentTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=0', DocumentTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=0', DocumentTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', DocumentTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', DocumentTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=1', DocumentTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', DocumentTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', DocumentTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', DocumentTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', DocumentTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', DocumentTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=0', DocumentTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=0', DocumentTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=0', DocumentTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=0', DocumentTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=0', DocumentTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=0', DocumentTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=1', DocumentTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', DocumentTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=1', DocumentTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=1', DocumentTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=1', DocumentTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=1', DocumentTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=1', DocumentTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_TracedBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', DocumentTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', DocumentConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', DocumentConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', DocumentConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', DocumentConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', DocumentConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', DocumentConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', DocumentConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', DocumentConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', DocumentConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', DocumentConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', DocumentConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', DocumentConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', DocumentConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_ConstLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', DocumentConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=0', DocumentViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=0', DocumentViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', DocumentViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', DocumentViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=0', DocumentViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 hosts=0', DocumentViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=1', DocumentViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', DocumentViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', DocumentViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', DocumentViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=1', DocumentViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 hosts=1', DocumentViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', DocumentViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_ViewLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', DocumentViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', DocumentFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', DocumentFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', DocumentFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', DocumentFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', DocumentFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', DocumentFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', DocumentFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', DocumentFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', DocumentFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', DocumentFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', DocumentFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', DocumentFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', DocumentFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', DocumentFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', DocumentFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', DocumentFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', DocumentFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', DocumentFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', DocumentFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', DocumentFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', DocumentFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure Document_FactLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', DocumentFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', ListPlusLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListPlusLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListPlusLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', ListPlusLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListPlusLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListPlusLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListPlusLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListPlusLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListPlusLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Lines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListPlusLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', ListPlusBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListPlusBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListPlusBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', ListPlusBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListPlusBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListPlusBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListPlusBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListPlusBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListPlusBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_Box_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListPlusBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=0', ListPlusTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', ListPlusTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=0', ListPlusTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', ListPlusTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=0', ListPlusTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=0', ListPlusTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', ListPlusTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', ListPlusTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=1', ListPlusTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', ListPlusTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', ListPlusTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', ListPlusTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', ListPlusTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', ListPlusTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=0', ListPlusTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=0', ListPlusTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=0', ListPlusTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=0', ListPlusTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=0', ListPlusTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=0', ListPlusTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=1', ListPlusTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', ListPlusTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=1', ListPlusTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=1', ListPlusTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=1', ListPlusTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=1', ListPlusTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=1', ListPlusTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_TracedBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', ListPlusTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListPlusConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', ListPlusConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListPlusConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', ListPlusConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListPlusConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListPlusConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', ListPlusConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', ListPlusConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', ListPlusConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', ListPlusConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', ListPlusConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', ListPlusConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', ListPlusConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ConstLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', ListPlusConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=0', ListPlusViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=0', ListPlusViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', ListPlusViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListPlusViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=0', ListPlusViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 hosts=0', ListPlusViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=1', ListPlusViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', ListPlusViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', ListPlusViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListPlusViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=1', ListPlusViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 hosts=1', ListPlusViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', ListPlusViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_ViewLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', ListPlusViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', ListPlusFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListPlusFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListPlusFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', ListPlusFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListPlusFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListPlusFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListPlusFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListPlusFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListPlusFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListPlusFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', ListPlusFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListPlusFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListPlusFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListPlusFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', ListPlusFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListPlusFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListPlusFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListPlusFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListPlusFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListPlusFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListPlusFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure ListPlus_FactLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListPlusFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_Lines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_Lines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', ListLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_Lines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_Lines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_Lines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=1', ListLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_Lines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_Lines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_Lines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_Lines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_Lines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_Lines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=2', ListLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_Lines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=2', ListLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_Lines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_Lines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_Box_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_Box_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', ListBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_Box_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_Box_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_Box_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=1', ListBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_Box_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_Box_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_Box_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_Box_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_Box_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_Box_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=2', ListBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_Box_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=2', ListBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_Box_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_Box_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=0', ListTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', ListTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=0', ListTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=0', ListTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', ListTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=1', ListTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', ListTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', ListTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB2;CurrB2;GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] close[] hosts=1', ListTracedLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetB2;GetB3;GetB2;GetB2;CurrB2;] true:B2[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', ListTracedLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=2', ListTracedLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] close[] hosts=2', ListTracedLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] close[] hosts=1', ListTracedLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;GetB2;GetB3;GetC4;GetA1;GetA1;CurrA1;] true:B2[GetB2;GetB2;CurrB2;] true:B3[GetB3;GetB3;CurrB3;] true:C4[GetC4;GetC4;CurrC4;] true:C4[] true:B3[GetB3;GetB3;CurrB3;] close[] hosts=1', ListTracedLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=0', ListTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=0', ListTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=0', ListTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=0', ListTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=1', ListTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=1', ListTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=1', ListTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', ListTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;GetB3;CurrB3;] true:C4[GetC4;CurrC4;] close[] hosts=1', ListTracedBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2[Open;GetA1;CurrA1;GetA1;CurrA1;GetB2;CurrB2;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] close[] hosts=1', ListTracedBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;GetA1;CurrA1;] close[] hosts=2', ListTracedBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] close[] hosts=2', ListTracedBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1[Open;GetA1;CurrA1;] close[] hosts=1', ListTracedBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_TracedBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1[Open;GetA1;CurrA1;GetA1;CurrA1;] true:B2[GetB2;CurrB2;] true:B3[GetB3;CurrB3;] true:C4[GetC4;CurrC4;] false:C4[] true:B3[GetB3;CurrB3;] close[] hosts=1', ListTracedBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual(' hosts=0', ListConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: false: false: false: false: hosts=0', ListConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('false: false: hosts=0', ListConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual(' false: false: hosts=0', ListConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=1', ListConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 hosts=1', ListConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual(' hosts=1', ListConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: false: false: false: false: hosts=1', ListConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('false: false: hosts=1', ListConstLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual(' false: false: hosts=1', ListConstLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=2', ListConstLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 hosts=2', ListConstLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', ListConstLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_ConstLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', ListConstLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=0', ListViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=0', ListViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 false:B3 hosts=0', ListViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 hosts=1', ListViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B2 true:B3 hosts=1', ListViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=1', ListViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', ListViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 false:B3 hosts=1', ListViewLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListViewLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 hosts=2', ListViewLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B2 true:B3 hosts=2', ListViewLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('B2 hosts=1', ListViewLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_ViewLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:B2 true:B3 false:B3 false:B3 true:B3 true:B2 hosts=1', ListViewLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FactBox_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FactBox_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=0', ListFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FactBox_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FactBox_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FactBox_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FactBox_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', ListFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FactBox_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FactBox_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FactBox_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListFactBox('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FactBox_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListFactBox('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FactBox_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListFactBox('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FactBox_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListFactBox('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FactBox_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListFactBox('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FactBox_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 false:C4 true:B3 hosts=1', ListFactBox('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FactLines_NoRow_OpenView_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FactLines_NoRow_OpenView_Moves()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=0', ListFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FactLines_NoRow_OpenView_GoToKey()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:B3 true:C4 hosts=0', ListFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FactLines_NoRow_OpenView_Filter()
    begin
        Initialize(false, false);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=0', ListFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FactLines_NoRow_OpenEdit_Value()
    begin
        Initialize(false, false);
        Assert.AreEqual('A1 hosts=0', ListFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FactLines_NoRow_OpenEdit_First()
    begin
        Initialize(false, false);
        Assert.AreEqual('true:A1 true:B2 hosts=0', ListFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FactLines_FilterWithoutMatch_OpenView_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FactLines_FilterWithoutMatch_OpenView_Moves()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListFactLines('OpenView', 'F N N N L P'), 'the part');
    end;

    [Test]
    procedure List_FactLines_FilterWithoutMatch_OpenView_GoToKey()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:B3 true:C4 hosts=1', ListFactLines('OpenView', 'K N'), 'the part');
    end;

    [Test]
    procedure List_FactLines_FilterWithoutMatch_OpenView_Filter()
    begin
        Initialize(true, true);
        Assert.AreEqual('B2 true:B2 true:B3 hosts=1', ListFactLines('OpenView', 'S F N'), 'the part');
    end;

    [Test]
    procedure List_FactLines_FilterWithoutMatch_OpenEdit_Value()
    begin
        Initialize(true, true);
        Assert.AreEqual('A1 hosts=1', ListFactLines('OpenEdit', '.'), 'the part');
    end;

    [Test]
    procedure List_FactLines_FilterWithoutMatch_OpenEdit_First()
    begin
        Initialize(true, true);
        Assert.AreEqual('true:A1 true:B2 hosts=1', ListFactLines('OpenEdit', 'F N'), 'the part');
    end;

    [Test]
    procedure List_FactLines_Row_OpenView_Value()
    begin
        Initialize(true, false);
        Assert.AreEqual('A1 hosts=1', ListFactLines('OpenView', '.'), 'the part');
    end;

    [Test]
    procedure List_FactLines_Row_OpenView_Moves()
    begin
        Initialize(true, false);
        Assert.AreEqual('true:A1 true:B2 true:B3 true:C4 true:C4 true:B3 hosts=1', ListFactLines('OpenView', 'F N N N L P'), 'the part');
    end;
}
