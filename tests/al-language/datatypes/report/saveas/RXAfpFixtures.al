// A dataset column whose AutoFormatExpression calls a procedure: when Business Central calls it. The procedures log each call
// and insert one row, so a test reads the order and the writes.
table 80410 "RX AFP Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Amt; Decimal) { }
        field(3; FieldAmt; Decimal) { AutoFormatType = 1; }
        field(4; Txt; Text[50]) { }
        field(5; Nothing; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    procedure Currency(C: Text): Text
    var
        Log: Codeunit "RX AFP Log";
    begin
        Log.AddCall(C);
        exit('EUR');
    end;

    procedure Bare(): Text
    begin
        exit(Currency('Bare'));
    end;
}

table 80411 "RX AFP Kid"
{
    fields
    {
        field(1; Ref; Integer) { }
        field(2; Id; Integer) { }
    }
    keys { key(PK; Ref, Id) { Clustered = true; } }
}

table 80412 "RX AFP Call"
{
    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Tag; Text[50]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 80411 "RX AFP Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Fail: Boolean;

    procedure Reset(NewFail: Boolean)
    begin
        All.Clear();
        Fail := NewFail;
    end;

    procedure Add(T: Text)
    begin
        All.Append(T + ';');
    end;

    procedure AddCall(Tag: Text)
    var
        Call: Record "RX AFP Call";
    begin
        Add('fmt' + Tag);
        Call.Tag := CopyStr(Tag, 1, MaxStrLen(Call.Tag));
        Call.Insert();
        if Fail then
            Error('FMT ERR ' + Tag);
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;
}

codeunit 80412 "RX AFP Helper"
{
    procedure Currency(C: Text): Text
    var
        Log: Codeunit "RX AFP Log";
    begin
        Log.AddCall(C);
        exit('EUR');
    end;
}

report 80410 "RX AFP Kinds"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RXAfpKinds.docx';

    dataset
    {
        dataitem(Head; "RX AFP Row")
        {
            column(NoType; Head.Amt) { AutoFormatExpression = Fmt('NoType', 'EUR'); }
            column(Type0; Head.Amt) { AutoFormatType = 0; AutoFormatExpression = Fmt('Type0', 'EUR'); }
            column(Type1; Head.Amt) { AutoFormatType = 1; AutoFormatExpression = Fmt('Type1', 'EUR'); }
            column(Type2; Head.Amt) { AutoFormatType = 2; AutoFormatExpression = Fmt('Type2', 'EUR'); }
            column(Type4; Head.Amt) { AutoFormatType = 4; AutoFormatExpression = Fmt('Type4', 'EUR'); }
            column(Type5; Head.Amt) { AutoFormatType = 5; AutoFormatExpression = Fmt('Type5', 'EUR'); }
            column(Type10; Head.Amt) { AutoFormatType = 10; AutoFormatExpression = Fmt('Type10', '1,EUR'); }
            column(Type11; Head.Amt) { AutoFormatType = 11; AutoFormatExpression = Fmt('Type11', '<Precision,3:3><Standard Format,0>'); }
            column(FieldType; Head.FieldAmt) { AutoFormatExpression = Fmt('FieldType', 'EUR'); }
            column(Whole; Head.Id) { AutoFormatType = 1; AutoFormatExpression = Fmt('Whole', 'EUR'); }
            column(Words; Head.Txt) { AutoFormatType = 1; AutoFormatExpression = Fmt('Words', 'EUR'); }
            column(Zero; Head.Nothing) { AutoFormatType = 1; AutoFormatExpression = Fmt('Zero', 'EUR'); }
            column(TableProc; Head.Amt) { AutoFormatType = 1; AutoFormatExpression = Head.Currency('TableProc'); }
            column(NoBrackets; Head.Amt) { AutoFormatType = 1; AutoFormatExpression = Head.Bare; }
            column(UnitProc; Head.Amt) { AutoFormatType = 1; AutoFormatExpression = Helper.Currency('UnitProc'); }
            column(Inside; Head.Amt) { AutoFormatType = 1; AutoFormatExpression = CopyStr(Fmt('Inside', 'EUR'), 1, 10); }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec' + Format(Head.Id));
            end;
        }
    }

    var
        Log: Codeunit "RX AFP Log";
        Helper: Codeunit "RX AFP Helper";

    local procedure Src(C: Text): Decimal
    begin
        Log.Add('src' + C);
        exit(Head.Amt);
    end;

    local procedure Fmt(C: Text; Result: Text): Text
    begin
        Log.AddCall(C);
        exit(Result);
    end;
}

report 80411 "RX AFP Order"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RXAfpOrder.docx';

    dataset
    {
        dataitem(Head; "RX AFP Row")
        {
            column(ColA; Src('A')) { AutoFormatType = 1; AutoFormatExpression = Fmt('A', 'EUR'); }
            column(ColB; Src('B')) { AutoFormatType = 2; AutoFormatExpression = Fmt('B', 'EUR'); }
            dataitem(Kid; "RX AFP Kid")
            {
                DataItemLink = Ref = field(Id);
                column(KidAmt; Src('K')) { AutoFormatType = 1; AutoFormatExpression = Fmt('K', 'EUR'); }
            }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec' + Format(Head.Id));
            end;
        }
    }

    var
        Log: Codeunit "RX AFP Log";
        Helper: Codeunit "RX AFP Helper";

    local procedure Src(C: Text): Decimal
    begin
        Log.Add('src' + C);
        exit(Head.Amt);
    end;

    local procedure Fmt(C: Text; Result: Text): Text
    begin
        Log.AddCall(C);
        exit(Result);
    end;
}
