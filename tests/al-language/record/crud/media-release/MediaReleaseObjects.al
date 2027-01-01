table 90180 "LT MRM Blob"
{
    TableType = Temporary;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90205 "LT MRM Other"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

page 90180 "LT MRM Card"
{
    PageType = Card;
    SourceTable = "LT MRM Modify";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Counter; Rec.Counter)
            {
                ApplicationArea = All;

                trigger OnValidate()
                var
                    Temp: Record "LT MRM Blob" temporary;
                    Log: Codeunit "LT MRM Log";
                    OutS: OutStream;
                    InS: InStream;
                begin
                    Temp.Data.CreateOutStream(OutS);
                    OutS.WriteText('second');
                    Temp.Data.CreateInStream(InS);
                    Rec.Content.ImportStream(InS, 'b.txt');
                    Log.NoteMedia(Rec.Content.MediaId());
                end;
            }
        }
    }
}

table 90181 "LT MRM Two Media"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Other; Media) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90182 "LT MRM Two Sets"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Pics; MediaSet) { }
        field(3; More; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90183 "LT MRM Set Only"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Pics; MediaSet) { }
        field(3; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90184 "LT MRM Modify"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90185 "LT MRM Orphan"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90186 "LT MRM Drop"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90187 "LT MRM D 01"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90188 "LT MRM D 02"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('od', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

table 90189 "LT MRM D 03"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Other: Record "LT MRM Other";
    begin
        Other.Init();
        Other."Entry No." := 0;
        Other.Insert();
    end;
}

table 90190 "LT MRM D 04"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Later: Record "LT MRM D 04";
        Temp: Record "LT MRM Blob" temporary;
        OutS: OutStream;
        InS: InStream;
        Log: Codeunit "LT MRM Log";
        J: Integer;
    begin
        if Later.Get(Rec."No." + 1) then begin
            Temp.Data.CreateOutStream(OutS);
            OutS.WriteText('late' + Format(Later."No."));
            Temp.Data.CreateInStream(InS);
            Later.Pics.ImportStream(InS, 'late');
            Later.Modify();
            for J := 1 to Later.Pics.Count() do
                Log.NoteItem(Later."No.", Later.Pics.Item(J));
        end;
    end;
}

table 90191 "LT MRM D 05"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90192 "LT MRM D 06"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90193 "LT MRM D 07"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90194 "LT MRM D 08"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90195 "LT MRM D 09"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90196 "LT MRM D 10"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('od', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

table 90197 "LT MRM D 11"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90198 "LT MRM D 12"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Other: Record "LT MRM Other";
    begin
        Other.Init();
        Other."Entry No." := 0;
        Other.Insert();
    end;
}

table 90199 "LT MRM D 13"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Later: Record "LT MRM D 13";
        Temp: Record "LT MRM Blob" temporary;
        OutS: OutStream;
        InS: InStream;
        Log: Codeunit "LT MRM Log";
        J: Integer;
    begin
        if Later.Get(Rec."No." + 1) then begin
            Temp.Data.CreateOutStream(OutS);
            OutS.WriteText('late' + Format(Later."No."));
            Temp.Data.CreateInStream(InS);
            Later.Pics.ImportStream(InS, 'late');
            Later.Modify();
            for J := 1 to Later.Pics.Count() do
                Log.NoteItem(Later."No.", Later.Pics.Item(J));
        end;
    end;
}

table 90200 "LT MRM D 14"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('od', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

table 90201 "LT MRM D 15"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('od', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

table 90202 "LT MRM D 16"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('od', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

table 90203 "LT MRM D 17"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('od', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

table 90204 "LT MRM D 18"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Counter; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('od', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90191 "LT MRM D 05 Ext" extends "LT MRM D 05"
{
    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xb', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90192 "LT MRM D 06 Ext" extends "LT MRM D 06"
{
    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xo', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90193 "LT MRM D 07 Ext" extends "LT MRM D 07"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xa', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90196 "LT MRM D 10 Ext" extends "LT MRM D 10"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xa', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90197 "LT MRM D 11 Ext" extends "LT MRM D 11"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xa', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90198 "LT MRM D 12 Ext" extends "LT MRM D 12"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xa', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90199 "LT MRM D 13 Ext" extends "LT MRM D 13"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xa', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90201 "LT MRM D 15 Ext" extends "LT MRM D 15"
{
    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xb', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90202 "LT MRM D 16 Ext" extends "LT MRM D 16"
{
    trigger OnDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xo', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90203 "LT MRM D 17 Ext" extends "LT MRM D 17"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xa', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}

tableextension 90204 "LT MRM D 18 Ext" extends "LT MRM D 18"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MRM Log";
    begin
        Log.At('xa', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}
