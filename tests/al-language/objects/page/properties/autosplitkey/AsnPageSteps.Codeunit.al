/// <summary>
/// Runs a list of steps on one of the AutoSplitKey pages and returns what happened as text.
/// Seed: stored rows as `number:name`, then `:tag` (or `:sequence number` on the sorted pages), with `head/` in front for another
/// head than H1; `#150` stores 150 rows named r with the numbers 10000, 20000, ...
/// Steps: page calls (First, Last, Next, Prev, New, Name=, No=, Tag=, Filter= on Tag, Key= is GoToKey, Rec= is GoToRecord, Head= is GoToKey
/// on the card, Host= invokes an action of the card, Load= invokes LoadRows), test code (Commit, Del= deletes the rows in this line
/// number filter with RecordRef.DeleteAll and commits; Drop=, DropAll=, RefDel= and DelAll= delete them with Record.Delete per
/// row, Record.DeleteAll, RecordRef.Delete per row and RecordRef.DeleteAll, without Commit; Ins= stores a row) and See, which notes the line number and name the page shows. A step with `?` runs alone in an
/// asserterror block and notes the error text and code, or `fine`.
/// RunPlain runs the same steps without the outer asserterror of Run.
/// Result: the notes, `!step error [code]` when a step raised and ended the run, then `|` and the stored rows in primary key order
/// (rows named r are only counted).
/// </summary>
codeunit 94401 "ASN Page Steps"
{
    var
        ListPage: TestPage "ASN List";
        CardPage: TestPage "ASN Card";
        SeqAscList: TestPage "ASN List Seq Ascending";
        SeqDescList: TestPage "ASN List Seq Descending";
        KeyDescList: TestPage "ASN List Key Descending";
        SeqAscCard: TestPage "ASN Card Seq Ascending";
        SeqDescCard: TestPage "ASN Card Seq Descending";
        KeyDescCard: TestPage "ASN Card Key Descending";
        BigList: TestPage "ASN Big List";
        DecList: TestPage "ASN Decimal List";
        BigKeysList: TestPage "ASN Big Two Key List";
        DecKeysList: TestPage "ASN Decimal Two Key List";
        BigCard: TestPage "ASN Big Card";
        DecCard: TestPage "ASN Decimal Card";
        Sheet: TestPage "ASN Worksheet";
        DelayedSheet: TestPage "ASN Delayed Worksheet";
        TempSheet: TestPage "ASN Temporary Worksheet";
        FilterSheet: TestPage "ASN Filtered Worksheet";
        PageKind: Text;
        CurrentStep: Text;
        Notes: Text;

    procedure Run(Kind: Text; Seed: Text; Steps: Text): Text
    var
        Step: Text;
    begin
        PageKind := Kind;
        StoreSeed(Seed);
        Commit();
        asserterror begin
            RunStep('Open');
            foreach Step in Steps.Split(' ') do
                RunStep(Step);
            RunStep('Close');
            Notes += '| ' + StoredRows();
            Error('done');
        end;
        if GetLastErrorText() <> 'done' then
            Notes += '!' + CurrentStep + ' ' + LastError() + ' | ' + StoredRows();
        exit(Notes.Trim());
    end;

    local procedure RunStep(Step: Text)
    var
        Name: Text;
        Value: Text;
    begin
        CurrentStep := Step;
        Name := Step.Split('=').Get(1);
        if Step.Contains('=') then
            Value := Step.Split('=').Get(2);
        if not Name.EndsWith('?') then begin
            DoStep(Name, Value);
            exit;
        end;
        ClearLastError();
        asserterror begin
            DoStep(Name.TrimEnd('?'), Value);
            Error('fine');
        end;
        if GetLastErrorText() = 'fine' then
            Notes += Name + 'fine '
        else
            Notes += Name + LastError() + ' ';
    end;

    local procedure LastError(): Text
    begin
        exit(GetLastErrorText() + ' [' + GetLastErrorCode() + ']');
    end;

    local procedure See(ShownNo: Text; ShownName: Text)
    begin
        Notes += 'at=' + ShownNo + '/' + ShownName + ' ';
    end;

    local procedure DoStep(Step: Text; Value: Text)
    begin
        case Step of
            'Commit':
                Commit();
            'Del':
                DeleteRows(Value);
            'DelAll':
                RefDeleteAll(Value);
            'RefDel':
                RefDelete(Value);
            'Drop':
                TypedDelete(Value);
            'DropAll':
                TypedDeleteAll(Value);
            'Ins':
                StoreRow(Value);
            else
                case PageKind of
                    'List': OnList(Step, Value);
                    'Card': OnCard(Step, Value);
                    'SeqAscList': OnSeqAscList(Step, Value);
                    'SeqDescList': OnSeqDescList(Step, Value);
                    'KeyDescList': OnKeyDescList(Step, Value);
                    'SeqAscPart': OnSeqAscCard(Step, Value);
                    'SeqDescPart': OnSeqDescCard(Step, Value);
                    'KeyDescPart': OnKeyDescCard(Step, Value);
                    'BigList': OnBigList(Step, Value);
                    'DecList': OnDecList(Step, Value);
                    'BigKeysList': OnBigKeysList(Step, Value);
                    'DecKeysList': OnDecKeysList(Step, Value);
                    'BigPart': OnBigCard(Step, Value);
                    'DecPart': OnDecCard(Step, Value);
                    'Sheet': OnSheet(Step, Value);
                    'DelayedSheet': OnDelayedSheet(Step, Value);
                    'TempSheet': OnTempSheet(Step, Value);
                    'FilterSheet': OnFilterSheet(Step, Value);
                end;
        end;
    end;

    local procedure OnList(Step: Text; Value: Text)
    var
        Row: Record "ASN Row";
    begin
        case Step of
            'Open': ListPage.OpenEdit();
            'Close': ListPage.Close();
            'First': ListPage.First();
            'Last': ListPage.Last();
            'Next': ListPage.Next();
            'Prev': ListPage.Previous();
            'New': ListPage.New();
            'See': See(ListPage."Line No.".Value(), ListPage.Name.Value());
            'Name': ListPage.Name.SetValue(Value);
            'No': ListPage."Line No.".SetValue(Value);
            'Tag': ListPage.Tag.SetValue(Value);
            'Filter': ListPage.Filter.SetFilter(Tag, Value);
            'Key': ListPage.GoToKey(ToInteger(Value));
            'Rec':
                begin
                    Row.Get(ToInteger(Value));
                    ListPage.GoToRecord(Row);
                end;
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnCard(Step: Text; Value: Text)
    var
        Line: Record "ASN Line";
    begin
        case Step of
            'Open': CardPage.OpenEdit();
            'Close': CardPage.Close();
            'First': CardPage.Lines.First();
            'Last': CardPage.Lines.Last();
            'Next': CardPage.Lines.Next();
            'Prev': CardPage.Lines.Previous();
            'New': CardPage.Lines.New();
            'See': See(CardPage.Lines."Line No.".Value(), CardPage.Lines.Name.Value());
            'Name': CardPage.Lines.Name.SetValue(Value);
            'No': CardPage.Lines."Line No.".SetValue(Value);
            'Tag': CardPage.Lines.Tag.SetValue(Value);
            'Filter': CardPage.Lines.Filter.SetFilter(Tag, Value);
            'Key': CardPage.Lines.GoToKey('H1', ToInteger(Value));
            'Rec':
                begin
                    Line.Get('H1', ToInteger(Value));
                    CardPage.Lines.GoToRecord(Line);
                end;
            'Head': CardPage.GoToKey(Value);
            'Host':
                case Value of
                    'Nothing': CardPage.DoNothing.Invoke();
                    'Update': CardPage.UpdatePage.Invoke();
                    'UpdateSave': CardPage.UpdateAndSave.Invoke();
                    else
                        UnknownStep(Value);
                end;
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnSeqAscList(Step: Text; Value: Text)
    begin
        case Step of
            'Open': SeqAscList.OpenEdit();
            'Close': SeqAscList.Close();
            'First': SeqAscList.First();
            'Last': SeqAscList.Last();
            'Next': SeqAscList.Next();
            'New': SeqAscList.New();
            'See': See(SeqAscList."Line No.".Value(), SeqAscList.Name.Value());
            'Name': SeqAscList.Name.SetValue(Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnSeqDescList(Step: Text; Value: Text)
    begin
        case Step of
            'Open': SeqDescList.OpenEdit();
            'Close': SeqDescList.Close();
            'First': SeqDescList.First();
            'Last': SeqDescList.Last();
            'Next': SeqDescList.Next();
            'New': SeqDescList.New();
            'See': See(SeqDescList."Line No.".Value(), SeqDescList.Name.Value());
            'Name': SeqDescList.Name.SetValue(Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnKeyDescList(Step: Text; Value: Text)
    begin
        case Step of
            'Open': KeyDescList.OpenEdit();
            'Close': KeyDescList.Close();
            'First': KeyDescList.First();
            'Last': KeyDescList.Last();
            'Next': KeyDescList.Next();
            'New': KeyDescList.New();
            'See': See(KeyDescList."Line No.".Value(), KeyDescList.Name.Value());
            'Name': KeyDescList.Name.SetValue(Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnSeqAscCard(Step: Text; Value: Text)
    begin
        case Step of
            'Open': SeqAscCard.OpenEdit();
            'Close': SeqAscCard.Close();
            'First': SeqAscCard.Lines.First();
            'Last': SeqAscCard.Lines.Last();
            'Next': SeqAscCard.Lines.Next();
            'New': SeqAscCard.Lines.New();
            'See': See(SeqAscCard.Lines."Line No.".Value(), SeqAscCard.Lines.Name.Value());
            'Name': SeqAscCard.Lines.Name.SetValue(Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnSeqDescCard(Step: Text; Value: Text)
    begin
        case Step of
            'Open': SeqDescCard.OpenEdit();
            'Close': SeqDescCard.Close();
            'First': SeqDescCard.Lines.First();
            'Last': SeqDescCard.Lines.Last();
            'Next': SeqDescCard.Lines.Next();
            'New': SeqDescCard.Lines.New();
            'See': See(SeqDescCard.Lines."Line No.".Value(), SeqDescCard.Lines.Name.Value());
            'Name': SeqDescCard.Lines.Name.SetValue(Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnKeyDescCard(Step: Text; Value: Text)
    begin
        case Step of
            'Open': KeyDescCard.OpenEdit();
            'Close': KeyDescCard.Close();
            'First': KeyDescCard.Lines.First();
            'Last': KeyDescCard.Lines.Last();
            'Next': KeyDescCard.Lines.Next();
            'New': KeyDescCard.Lines.New();
            'See': See(KeyDescCard.Lines."Line No.".Value(), KeyDescCard.Lines.Name.Value());
            'Name': KeyDescCard.Lines.Name.SetValue(Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnBigList(Step: Text; Value: Text)
    begin
        case Step of
            'Open': BigList.OpenEdit();
            'Close': BigList.Close();
            'First': BigList.First();
            'Last': BigList.Last();
            'Next': BigList.Next();
            'New': BigList.New();
            'See': See(BigList."Line No.".Value(), BigList.Name.Value());
            'Name': BigList.Name.SetValue(Value);
            'Tag': BigList.Tag.SetValue(Value);
            'Filter': BigList.Filter.SetFilter(Tag, Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnDecList(Step: Text; Value: Text)
    begin
        case Step of
            'Open': DecList.OpenEdit();
            'Close': DecList.Close();
            'First': DecList.First();
            'Last': DecList.Last();
            'Next': DecList.Next();
            'New': DecList.New();
            'See': See(DecList."Line No.".Value(), DecList.Name.Value());
            'Name': DecList.Name.SetValue(Value);
            'Tag': DecList.Tag.SetValue(Value);
            'Filter': DecList.Filter.SetFilter(Tag, Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnBigKeysList(Step: Text; Value: Text)
    begin
        case Step of
            'Open': BigKeysList.OpenEdit();
            'Close': BigKeysList.Close();
            'First': BigKeysList.First();
            'Last': BigKeysList.Last();
            'Next': BigKeysList.Next();
            'New': BigKeysList.New();
            'See': See(BigKeysList."Line No.".Value(), BigKeysList.Name.Value());
            'Name': BigKeysList.Name.SetValue(Value);
            'Tag': BigKeysList.Tag.SetValue(Value);
            'Filter': BigKeysList.Filter.SetFilter(Tag, Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnDecKeysList(Step: Text; Value: Text)
    begin
        case Step of
            'Open': DecKeysList.OpenEdit();
            'Close': DecKeysList.Close();
            'First': DecKeysList.First();
            'Last': DecKeysList.Last();
            'Next': DecKeysList.Next();
            'New': DecKeysList.New();
            'See': See(DecKeysList."Line No.".Value(), DecKeysList.Name.Value());
            'Name': DecKeysList.Name.SetValue(Value);
            'Tag': DecKeysList.Tag.SetValue(Value);
            'Filter': DecKeysList.Filter.SetFilter(Tag, Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnBigCard(Step: Text; Value: Text)
    begin
        case Step of
            'Open': BigCard.OpenEdit();
            'Close': BigCard.Close();
            'First': BigCard.Lines.First();
            'Last': BigCard.Lines.Last();
            'Next': BigCard.Lines.Next();
            'New': BigCard.Lines.New();
            'See': See(BigCard.Lines."Line No.".Value(), BigCard.Lines.Name.Value());
            'Name': BigCard.Lines.Name.SetValue(Value);
            'Tag': BigCard.Lines.Tag.SetValue(Value);
            'Filter': BigCard.Lines.Filter.SetFilter(Tag, Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnDecCard(Step: Text; Value: Text)
    begin
        case Step of
            'Open': DecCard.OpenEdit();
            'Close': DecCard.Close();
            'First': DecCard.Lines.First();
            'Last': DecCard.Lines.Last();
            'Next': DecCard.Lines.Next();
            'New': DecCard.Lines.New();
            'See': See(DecCard.Lines."Line No.".Value(), DecCard.Lines.Name.Value());
            'Name': DecCard.Lines.Name.SetValue(Value);
            'Tag': DecCard.Lines.Tag.SetValue(Value);
            'Filter': DecCard.Lines.Filter.SetFilter(Tag, Value);
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnSheet(Step: Text; Value: Text)
    begin
        case Step of
            'Open': Sheet.OpenEdit();
            'Close': Sheet.Close();
            'First': Sheet.First();
            'New': Sheet.New();
            'See': See(Sheet."Line No.".Value(), Sheet.Name.Value());
            'Name': Sheet.Name.SetValue(Value);
            'Filter': Sheet.Filter.SetFilter(Tag, Value);
            'Load':
                begin
                    RequestLoad(Value);
                    Sheet.LoadRows.Invoke();
                end;
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnDelayedSheet(Step: Text; Value: Text)
    begin
        case Step of
            'Open': DelayedSheet.OpenEdit();
            'Close': DelayedSheet.Close();
            'New': DelayedSheet.New();
            'See': See(DelayedSheet."Line No.".Value(), DelayedSheet.Name.Value());
            'Name': DelayedSheet.Name.SetValue(Value);
            'Load':
                begin
                    RequestLoad(Value);
                    DelayedSheet.LoadRows.Invoke();
                end;
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnTempSheet(Step: Text; Value: Text)
    begin
        case Step of
            'Open': TempSheet.OpenEdit();
            'Close': TempSheet.Close();
            'First': TempSheet.First();
            'Next': TempSheet.Next();
            'New': TempSheet.New();
            'See': See(TempSheet."Line No.".Value(), TempSheet.Name.Value());
            'Name': TempSheet.Name.SetValue(Value);
            'Load':
                begin
                    RequestLoad(Value);
                    TempSheet.LoadRows.Invoke();
                end;
            else
                UnknownStep(Step);
        end;
    end;

    local procedure OnFilterSheet(Step: Text; Value: Text)
    begin
        case Step of
            'Open': FilterSheet.OpenEdit();
            'Close': FilterSheet.Close();
            'New': FilterSheet.New();
            'See': See(FilterSheet."Line No.".Value(), FilterSheet.Name.Value());
            'Name': FilterSheet.Name.SetValue(Value);
            'Load':
                begin
                    RequestLoad(Value);
                    FilterSheet.LoadRows.Invoke();
                end;
            else
                UnknownStep(Step);
        end;
    end;

    local procedure UnknownStep(Step: Text)
    begin
        Error('Step %1 is not known on %2.', Step, PageKind);
    end;

    local procedure ToInteger(Value: Text) Result: Integer
    begin
        Evaluate(Result, Value);
    end;

    /// <summary>`3` = three rows, F = then FindSet on Rec, U = then CurrPage.Update(false).</summary>
    local procedure RequestLoad(Value: Text)
    var
        Request: Record "ASN Load Request";
    begin
        Request.DeleteAll();
        Request."Row Count" := ToInteger(DelChr(Value, '=', 'FU'));
        Request."Find Set" := Value.Contains('F');
        Request."Update Page" := Value.Contains('U');
        Request.Insert();
        Commit();
    end;

    local procedure TableNo(): Integer
    begin
        case PageKind of
            'Card':
                exit(Database::"ASN Line");
            'SeqAscList', 'SeqDescList', 'KeyDescList':
                exit(Database::"ASN Sorted Row");
            'SeqAscPart', 'SeqDescPart', 'KeyDescPart':
                exit(Database::"ASN Sorted Line");
            'BigList':
                exit(Database::"ASN Big Row");
            'BigKeysList', 'BigPart':
                exit(Database::"ASN Big Line");
            'DecList':
                exit(Database::"ASN Decimal Row");
            'DecKeysList', 'DecPart':
                exit(Database::"ASN Decimal Line");
        end;
        exit(Database::"ASN Row");
    end;

    local procedure StoreSeed(Seed: Text)
    var
        Head: Record "ASN Head";
        Rows: RecordRef;
        Item: Text;
        No: Integer;
    begin
        Rows.Open(TableNo());
        Rows.DeleteAll();
        Head.DeleteAll();
        Head.Code := 'H1';
        Head.Insert();
        Head.Code := 'H2';
        Head.Insert();
        if Seed = '' then
            exit;
        if Seed.StartsWith('#') then begin
            for No := 1 to ToInteger(Seed.Substring(2)) do
                StoreRow(Format(No * 10000, 0, 9) + ':r:X');
            exit;
        end;
        foreach Item in Seed.Split(' ') do
            StoreRow(Item);
    end;

    local procedure StoreRow(Item: Text)
    var
        Row: RecordRef;
        LineNo: FieldRef;
        Whole: BigInteger;
        Number: Decimal;
        HeadCode: Text;
    begin
        HeadCode := 'H1';
        if Item.Contains('/') then begin
            HeadCode := Item.Split('/').Get(1);
            Item := Item.Split('/').Get(2);
        end;
        Row.Open(TableNo());
        if Row.FieldExist(1) then
            Row.Field(1).Value := HeadCode;
        LineNo := Row.Field(2);
        Evaluate(Number, Item.Split(':').Get(1), 9);
        Whole := Round(Number, 1, '<');
        if LineNo.Type() = FieldType::Decimal then
            LineNo.Value := Number
        else
            LineNo.Value := Whole;
        Row.Field(3).Value := Item.Split(':').Get(2);
        if Row.FieldExist(5) then
            Row.Field(5).Value := ToInteger(Item.Split(':').Get(3))
        else
            Row.Field(4).Value := Item.Split(':').Get(3);
        Row.Insert();
    end;

    procedure RunPlain(Kind: Text; Seed: Text; Steps: Text): Text
    var
        Step: Text;
    begin
        PageKind := Kind;
        StoreSeed(Seed);
        Commit();
        RunStep('Open');
        foreach Step in Steps.Split(' ') do
            RunStep(Step);
        RunStep('Close');
        Notes += '| ' + StoredRows();
        exit(Notes.Trim());
    end;

    local procedure RefDeleteAll(LineNoFilter: Text)
    var
        Rows: RecordRef;
    begin
        Rows.Open(TableNo());
        Rows.Field(2).SetFilter(LineNoFilter);
        Rows.DeleteAll();
    end;

    local procedure RefDelete(LineNoFilter: Text)
    var
        Rows: RecordRef;
    begin
        Rows.Open(TableNo());
        Rows.Field(2).SetFilter(LineNoFilter);
        Rows.FindSet();
        repeat
            Rows.Delete();
        until Rows.Next() = 0;
    end;

    local procedure TypedDelete(LineNoFilter: Text)
    var
        Row: Record "ASN Row";
        Line: Record "ASN Line";
    begin
        case PageKind of
            'List':
                begin
                    Row.SetFilter("Line No.", LineNoFilter);
                    Row.FindSet();
                    repeat
                        Row.Delete();
                    until Row.Next() = 0;
                end;
            'Card':
                begin
                    Line.SetFilter("Line No.", LineNoFilter);
                    Line.FindSet();
                    repeat
                        Line.Delete();
                    until Line.Next() = 0;
                end;
            else
                Error('Drop: no typed record for %1', PageKind);
        end;
    end;

    local procedure TypedDeleteAll(LineNoFilter: Text)
    var
        Row: Record "ASN Row";
        Line: Record "ASN Line";
    begin
        case PageKind of
            'List':
                begin
                    Row.SetFilter("Line No.", LineNoFilter);
                    Row.DeleteAll();
                end;
            'Card':
                begin
                    Line.SetFilter("Line No.", LineNoFilter);
                    Line.DeleteAll();
                end;
            else
                Error('DropAll: no typed record for %1', PageKind);
        end;
    end;

    local procedure DeleteRows(LineNoFilter: Text)
    var
        Rows: RecordRef;
    begin
        Rows.Open(TableNo());
        Rows.Field(2).SetFilter(LineNoFilter);
        Rows.DeleteAll();
        Commit();
    end;

    local procedure StoredRows() Result: Text
    var
        Rows: RecordRef;
        Filler: Integer;
    begin
        Rows.Open(TableNo());
        if Rows.FindSet() then
            repeat
                if Format(Rows.Field(3).Value) = 'r' then
                    Filler += 1
                else begin
                    if Rows.FieldExist(1) then
                        Result += Format(Rows.Field(1).Value) + '/';
                    Result += Format(Rows.Field(2).Value, 0, 9) + ':' + Format(Rows.Field(3).Value) + ' ';
                end;
            until Rows.Next() = 0;
        if Filler > 0 then
            Result += '+' + Format(Filler);
    end;
}
