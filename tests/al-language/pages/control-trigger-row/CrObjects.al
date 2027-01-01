// local object: the table's OnModify and OnDelete write the trace each test compares
table 79288 "LT CR Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Status; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        L: Codeunit "LT CR Log";
    begin
        L.Add('TM' + Format("No.") + '=' + Status);
    end;

    trigger OnDelete()
    var
        L: Codeunit "LT CR Log";
    begin
        L.Add('TD' + Format("No."));
    end;
}

// local object: a row with a Blob field, and OnModify and OnDelete that write the trace
table 79289 "LT CR Blob Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Status; Text[30]) { }
        field(3; Data; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        L: Codeunit "LT CR Log";
    begin
        L.Add('TM' + Format("No.") + '=' + Status);
    end;

    trigger OnDelete()
    var
        L: Codeunit "LT CR Log";
    begin
        L.Add('TD' + Format("No."));
    end;
}

// local object: the trace log of this topic's tests (SingleInstance, one test codeunit uses it)
codeunit 79300 "LT CR Log"
{
    SingleInstance = true;

    var
        Text_: Text;
        ModeTxt: Text;
        BlobTxt: Text;
        RowCount: Integer;

    procedure Start(NewMode: Text; NewBlob: Text; NewRows: Integer)
    begin
        Text_ := '';
        ModeTxt := NewMode;
        BlobTxt := NewBlob;
        RowCount := NewRows;
        ClearLastError();
    end;

    procedure Add(Line: Text)
    begin
        Text_ += Line + '|';
    end;

    procedure Err()
    begin
        if GetLastErrorText() <> '' then
            Add('E ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Trace(): Text
    begin
        exit(Text_);
    end;

    procedure Mode(): Text
    begin
        exit(ModeTxt);
    end;

    procedure BlobState(): Text
    begin
        exit(BlobTxt);
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;
}

// local object: the work the control triggers under test do, shared by the pages below
codeunit 79301 "LT CR Work"
{
    var
        L: Codeunit "LT CR Log";

    procedure Go(var Rec: Record "LT CR Row"; Kind: Text)
    var
        Other: Record "LT CR Row";
        TempOther: Record "LT CR Row" temporary;
    begin
        L.Add('t' + Kind);
        case L.Mode() of
            'M':
                begin
                    Rec.Status := 'changed';
                    Rec.Modify(true);
                end;
            'S':
                Rec.Status := 'changed';
            'O':
                if Rec.IsTemporary() then begin
                    TempOther.Copy(Rec, true);
                    TempOther.Get(Rec."No.");
                    TempOther.Status := 'changed';
                    TempOther.Modify(true);
                end else begin
                    Other.Get(Rec."No.");
                    Other.Status := 'changed';
                    Other.Modify(true);
                end;
            'D':
                Rec.Delete(true);
        end;
    end;

    procedure GoBlob(var Rec: Record "LT CR Blob Row"; Kind: Text)
    var
        Other: Record "LT CR Blob Row";
        TempOther: Record "LT CR Blob Row" temporary;
        Stream: OutStream;
    begin
        L.Add('t' + Kind);
        case L.Mode() of
            'M':
                begin
                    Rec.Status := 'changed';
                    Rec.Modify(true);
                end;
            'S':
                Rec.Status := 'changed';
            'O':
                if Rec.IsTemporary() then begin
                    TempOther.Copy(Rec, true);
                    TempOther.Get(Rec."No.");
                    TempOther.Status := 'changed';
                    TempOther.Modify(true);
                end else begin
                    Other.Get(Rec."No.");
                    Other.Status := 'changed';
                    Other.Modify(true);
                end;
            'D':
                Rec.Delete(true);
            'B':
                begin
                    Rec.Data.CreateOutStream(Stream);
                    Stream.WriteText('by trigger');
                    Rec.Modify(true);
                end;
            'BS':
                begin
                    Rec.Data.CreateOutStream(Stream);
                    Stream.WriteText('by trigger');
                end;
        end;
    end;

    procedure Fill(var Rec: Record "LT CR Row")
    var
        I: Integer;
    begin
        for I := 1 to L.Rows() do begin
            Rec.Init();
            Rec."No." := I;
            Rec.Status := 'new' + Format(I);
            Rec.Insert();
        end;
    end;

    procedure FillBlob(var Rec: Record "LT CR Blob Row")
    var
        Stream: OutStream;
        I: Integer;
    begin
        for I := 1 to L.Rows() do begin
            Rec.Init();
            Clear(Rec.Data);
            Rec."No." := I;
            Rec.Status := 'new' + Format(I);
            if L.BlobState() = 'content' then begin
                Rec.Data.CreateOutStream(Stream);
                Stream.WriteText('seed');
            end;
            Rec.Insert();
        end;
    end;

    procedure Dump(var Rec: Record "LT CR Row")
    var
        Line: Text;
    begin
        if Rec.FindSet() then
            repeat
                Line += Format(Rec."No.") + '=' + Rec.Status + ' ';
            until Rec.Next() = 0;
        L.Add('rows ' + Line);
    end;

    procedure DumpBlob(var Rec: Record "LT CR Blob Row")
    var
        Line: Text;
    begin
        if Rec.FindSet() then
            repeat
                Rec.CalcFields(Data);
                Line += Format(Rec."No.") + '=' + Rec.Status + '/' + Format(Rec.Data.Length()) + ' ';
            until Rec.Next() = 0;
        L.Add('rows ' + Line);
    end;
}
