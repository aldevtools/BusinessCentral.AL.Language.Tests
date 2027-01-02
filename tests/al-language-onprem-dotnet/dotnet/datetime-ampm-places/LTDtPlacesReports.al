// Objects of codeunit 99429 "LT DtPl Tests". Every trigger writes the two .NET texts of 2023-01-15 15:04:05 to the log
// under the name of its place: ToString() and ToString('t').

dotnet
{
    assembly("mscorlib")
    {
        type("System.DateTime"; LtPlDateTime) { }
    }
}

codeunit 99428 "LT DtPl Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];
        Mode: Text;

    procedure Start(NewMode: Text)
    begin
        Clear(Entries);
        Mode := NewMode;
    end;

    procedure IsMode(Value: Text): Boolean
    begin
        exit(Mode = Value);
    end;

    // ToString() and ToString('t'), with U+202F spelled as <U+202F>. U+0020 stays a space.
    procedure Texts() Result: Text
    var
        Dn: DotNet LtPlDateTime;
        Raw: Text;
        Narrow: Text[1];
    begin
        Dn := Dn.DateTime(2023, 1, 15, 15, 4, 5);
        Raw := Dn.ToString() + ' | ' + Dn.ToString('t');
        Narrow[1] := 8239;
        Result := Raw.Replace(Narrow, '<U+202F>');
    end;

    procedure Add(Place: Text)
    begin
        Entries.Set(Place, Texts());
    end;

    procedure Read(Place: Text): Text
    begin
        if Entries.ContainsKey(Place) then
            exit(Entries.Get(Place));
        exit('not run');
    end;
}

report 99420 "LT DtPl Proc"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                Log.Add('preitem');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postitem');
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rpinit');
        end;

        trigger OnOpenPage()
        begin
            if Log.IsMode('page de') then
                CurrReport.FormatRegion := 'de-DE';
            if Log.IsMode('page en') then
                CurrReport.FormatRegion := 'en-US';
            if Log.IsMode('page lang') then
                CurrReport.Language := 1031;
            Log.Add('rpopen');
        end;

        trigger OnClosePage()
        begin
            Log.Add('rpclose');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT DtPl Log";
}

report 99421 "LT DtPl Proc De"
{
    ProcessingOnly = true;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                Log.Add('preitem');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postitem');
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rpinit');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rpopen');
        end;

        trigger OnClosePage()
        begin
            Log.Add('rpclose');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT DtPl Log";
}

report 99422 "LT DtPl Xml"
{
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(No; Number) { }
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rpinit');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rpopen');
        end;

        trigger OnClosePage()
        begin
            Log.Add('rpclose');
        end;
    }

    var
        Log: Codeunit "LT DtPl Log";
}

report 99423 "LT DtPl Xml De"
{
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(No; Number) { }
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rpinit');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rpopen');
        end;

        trigger OnClosePage()
        begin
            Log.Add('rpclose');
        end;
    }

    var
        Log: Codeunit "LT DtPl Log";
}

// No FormatRegion property. The log's mode says what the triggers set.
report 99424 "LT DtPl Set"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.IsMode('init de') then
            CurrReport.FormatRegion := 'de-DE';
        if Log.IsMode('init en') then
            CurrReport.FormatRegion := 'en-US';
        if Log.IsMode('init lang') then
            CurrReport.Language := 1031;
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        if Log.IsMode('pre de') then
            CurrReport.FormatRegion := 'de-DE';
        if Log.IsMode('pre en') then
            CurrReport.FormatRegion := 'en-US';
        if Log.IsMode('pre lang') or Log.IsMode('nest lang') then
            CurrReport.Language := 1031;
        Log.Add('pre');
        if Log.IsMode('nest') or Log.IsMode('nest lang') then
            Report.Run(Report::"LT DtPl Inner", false);
    end;

    procedure Show(): Text
    begin
        exit(Log.Texts());
    end;

    var
        Log: Codeunit "LT DtPl Log";
}

report 99425 "LT DtPl Set De"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.IsMode('init en') then
            CurrReport.FormatRegion := 'en-US';
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        if Log.IsMode('pre en') then
            CurrReport.FormatRegion := 'en-US';
        Log.Add('pre');
        if Log.IsMode('nest') then
            Report.Run(Report::"LT DtPl Inner", false);
    end;

    procedure Show(): Text
    begin
        exit(Log.Texts());
    end;

    var
        Log: Codeunit "LT DtPl Log";
}

report 99426 "LT DtPl Us"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    FormatRegion = 'en-US';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT DtPl Log";
}

report 99427 "LT DtPl Inner"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Log.Add('inner pre');
    end;

    var
        Log: Codeunit "LT DtPl Log";
}
