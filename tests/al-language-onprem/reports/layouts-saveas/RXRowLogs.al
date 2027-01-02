// Order of the calls of one test, for the report fixtures below (RXRowTests.Codeunit.al).
codeunit 98771 "RX Row Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;

    procedure Reset()
    begin
        All.Clear();
    end;

    procedure Add(T: Text)
    begin
        All.Append(T + ';');
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        Add('src');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        Add('fmt');
        exit('EUR');
    end;
}

// Order of the calls of one test, for the report fixtures below (RXRowExcelTests.Codeunit.al).
codeunit 98785 "RX Row Excel Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;

    procedure Reset()
    begin
        All.Clear();
    end;

    procedure Add(T: Text)
    begin
        All.Append(T + ';');
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        Add('src');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        Add('fmt');
        exit('EUR');
    end;
}

// Order of the calls of one test, for the report fixtures below (RXRowChosenTests.Codeunit.al).
codeunit 98787 "RX Row Chosen Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;

    procedure Reset()
    begin
        All.Clear();
    end;

    procedure Add(T: Text)
    begin
        All.Append(T + ';');
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        Add('src');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        Add('fmt');
        exit('EUR');
    end;
}

// Order of the calls of one test, for the report fixtures below (RXRowDefaultTests.Codeunit.al).
codeunit 98788 "RX Row Default Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;

    procedure Reset()
    begin
        All.Clear();
    end;

    procedure Add(T: Text)
    begin
        All.Append(T + ';');
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        Add('src');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        Add('fmt');
        exit('EUR');
    end;
}
