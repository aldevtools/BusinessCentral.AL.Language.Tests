table 80012 "RX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 80013 "RX Word Default"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxWordDefault;

    dataset
    {
        dataitem(Row; "RX Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    rendering
    {
        layout(RxWordDefault)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxWordDefault.docx';
        }
    }
}

report 80014 "RX Word Alpha"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxWordAlpha;

    dataset
    {
        dataitem(Row; "RX Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    rendering
    {
        layout(RxWordAlpha)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxWordAlpha.docx';
        }
    }
}

codeunit 80016 "RX Html Body"
{
    procedure Rows(N: Integer)
    var
        Row: Record "RX Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row.Id := I;
            Row.Txt := 'RXROW' + Format(I);
            Row.Insert();
        end;
    end;

    [TryFunction]
    local procedure TrySave(ReportId: Integer; var TempBlob: Codeunit "Temp Blob"; var Ok: Boolean)
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Ok := Report.SaveAs(ReportId, '', ReportFormat::Html, OutS);
    end;

    // Saves the report as Html into a Temp Blob and reads the whole text back with one InStream.Read (as Email Message Impl. reads a body).
    procedure Render(ReportId: Integer; var Body: Text; var Completed: Boolean; var Ok: Boolean; var Eos: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Body := '';
        ClearLastError();
        Completed := TrySave(ReportId, TempBlob, Ok);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Body);
        Eos := InS.EOS();
    end;

    procedure CountOf(Value: Text; Part: Text) N: Integer
    var
        P: Integer;
    begin
        P := StrPos(Value, Part);
        while P > 0 do begin
            N += 1;
            Value := CopyStr(Value, P + StrLen(Part));
            P := StrPos(Value, Part);
        end;
    end;
}
