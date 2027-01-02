// Fixtures for the Blob_* cells of "WB7 Rename Cascade Tests": what Rec and xRec of a related row show in a Blob field
// while a Rename of a record in another company raises the related table's after event.
table 70076 "WB7 Blob Parent"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[10]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

// The relation field is no key field: the cascade raises OnAfterModifyEvent.
table 70077 "WB7 Blob Child"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Parent; Code[10]) { TableRelation = "WB7 Blob Parent"; }
        field(3; Mode; Integer) { }
        field(4; Content; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// The relation field is a key field: the cascade raises OnAfterRenameEvent.
table 70078 "WB7 Blob Child Key"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Parent; Code[10]) { TableRelation = "WB7 Blob Parent"; }
        field(2; Id; Integer) { }
        field(3; Mode; Integer) { }
        field(4; Content; Blob) { }
    }
    keys { key(PK; Parent, Id) { Clustered = true; } }
}

// Mode: 0 read, 1 write xRec, 2 CalcFields then write xRec, 3 write Rec, 4 CalcFields then write Rec, 5 CalcFields then read.
codeunit 70087 "WB7 Blob Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"WB7 Blob Child", OnAfterModifyEvent, '', false, false)]
    local procedure Modified(var Rec: Record "WB7 Blob Child"; var xRec: Record "WB7 Blob Child")
    var
        LogMgt: Codeunit "WB7 Log Mgt";
        O: OutStream;
    begin
        if Rec.Mode in [2, 4, 5] then begin
            Rec.CalcFields(Content);
            xRec.CalcFields(Content);
        end;
        if Rec.Mode in [1, 2] then begin
            xRec.Content.CreateOutStream(O);
            O.WriteText('xx');
        end;
        if Rec.Mode in [3, 4] then begin
            Rec.Content.CreateOutStream(O);
            O.WriteText('xx');
        end;
        LogMgt.Add('rec hv=' + Format(Rec.Content.HasValue(), 0, 9) + ' len=' + Format(Rec.Content.Length(), 0, 9) + ' t=' + Rd(Rec));
        LogMgt.Add('xrec hv=' + Format(xRec.Content.HasValue(), 0, 9) + ' len=' + Format(xRec.Content.Length(), 0, 9) + ' t=' + Rd(xRec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"WB7 Blob Child Key", OnAfterRenameEvent, '', false, false)]
    local procedure Renamed(var Rec: Record "WB7 Blob Child Key"; var xRec: Record "WB7 Blob Child Key")
    var
        LogMgt: Codeunit "WB7 Log Mgt";
        O: OutStream;
    begin
        if Rec.Mode in [2, 4, 5] then begin
            Rec.CalcFields(Content);
            xRec.CalcFields(Content);
        end;
        if Rec.Mode in [1, 2] then begin
            xRec.Content.CreateOutStream(O);
            O.WriteText('xx');
        end;
        if Rec.Mode in [3, 4] then begin
            Rec.Content.CreateOutStream(O);
            O.WriteText('xx');
        end;
        LogMgt.Add('rec hv=' + Format(Rec.Content.HasValue(), 0, 9) + ' len=' + Format(Rec.Content.Length(), 0, 9) + ' t=' + RdKey(Rec));
        LogMgt.Add('xrec hv=' + Format(xRec.Content.HasValue(), 0, 9) + ' len=' + Format(xRec.Content.Length(), 0, 9) + ' t=' + RdKey(xRec));
    end;

    local procedure Rd(var R: Record "WB7 Blob Child") T: Text
    var
        I: InStream;
    begin
        R.Content.CreateInStream(I);
        I.ReadText(T);
    end;

    local procedure RdKey(var R: Record "WB7 Blob Child Key") T: Text
    var
        I: InStream;
    begin
        R.Content.CreateInStream(I);
        I.ReadText(T);
    end;
}
