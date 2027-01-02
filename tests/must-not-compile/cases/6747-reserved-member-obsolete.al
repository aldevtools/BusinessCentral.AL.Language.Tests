// @depends
// @expect AL0754 | The 'MNC RMN PO second' already defines a built-in member called 'Editable'. Choose another name for Method 'Editable', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN PO second' already defines a built-in member called 'LookupMode'. Choose another name for Method 'LookupMode', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN PO second' already defines a built-in member called 'PageCaption'. Choose another name for Method 'PageCaption', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN PO second' already defines a built-in member called 'PromptMode'. Choose another name for Method 'PromptMode', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN RO second' already defines a built-in member called 'Language'. Choose another name for Method 'Language', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN RO second' already defines a built-in member called 'FormatRegion'. Choose another name for Method 'FormatRegion', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN RO second' already defines a built-in member called 'Preview'. Choose another name for Method 'Preview', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN RO second' already defines a built-in member called 'PrintOnlyIfDetail'. Choose another name for Method 'PrintOnlyIfDetail', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN RO second' already defines a built-in member called 'NewPagePerRecord'. Choose another name for Method 'NewPagePerRecord', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN RO second' already defines a built-in member called 'UseRequestForm'. Choose another name for Method 'UseRequestForm', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'FieldDelimiter'. Choose another name for Method 'FieldDelimiter', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'FieldSeparator'. Choose another name for Method 'FieldSeparator', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'ImportFile'. Choose another name for Method 'ImportFile', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'RecordSeparator'. Choose another name for Method 'RecordSeparator', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'TableSeparator'. Choose another name for Method 'TableSeparator', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'TextEncoding'. Choose another name for Method 'TextEncoding', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'Destination'. Choose another name for Method 'Destination', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'Filename'. Choose another name for Method 'Filename', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN XO second' already defines a built-in member called 'Source'. Choose another name for Method 'Source', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN TO second' already defines a built-in member called 'ALIsEmpty'. Choose another name for Method 'ALIsEmpty', or it might cause runtime issues.
// @expect AL0754 | The 'MNC RMN QO second' already defines a built-in member called 'ALTopNumberOfRowsToReturn'. Choose another name for Method 'ALTopNumberOfRowsToReturn', or it might cause runtime issues.
// With `[Obsolete]` the reserved names of 6740 to 6746 compile, on a procedure and on a variable, and so does every later overload
// (al-runner issue 12387): only the first procedure of a name counts. Each line expected here is a procedure without it that comes first.
table 54090 "MNC RMN Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
}

page 54091 "MNC RMN PO proc"
{
    layout
    {
    }

    [Obsolete('x', '1.0')]
    procedure Editable()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure LookupMode()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PageCaption()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PromptMode()
    begin
    end;
}

page 54092 "MNC RMN PO var"
{
    layout
    {
    }

    var
        [Obsolete('x', '1.0')]
        Editable: Integer;
        [Obsolete('x', '1.0')]
        LookupMode: Integer;
        [Obsolete('x', '1.0')]
        PageCaption: Integer;
        [Obsolete('x', '1.0')]
        PromptMode: Integer;
}

page 54093 "MNC RMN PO first"
{
    layout
    {
    }

    [Obsolete('x', '1.0')]
    procedure Editable()
    begin
    end;

    procedure Editable(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure LookupMode()
    begin
    end;

    procedure LookupMode(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PageCaption()
    begin
    end;

    procedure PageCaption(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PromptMode()
    begin
    end;

    procedure PromptMode(B: Boolean)
    begin
    end;
}

page 54094 "MNC RMN PO second"
{
    layout
    {
    }

    procedure Editable()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Editable(B: Boolean)
    begin
    end;

    procedure LookupMode()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure LookupMode(B: Boolean)
    begin
    end;

    procedure PageCaption()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PageCaption(B: Boolean)
    begin
    end;

    procedure PromptMode()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PromptMode(B: Boolean)
    begin
    end;
}

report 54095 "MNC RMN RO proc"
{
    [Obsolete('x', '1.0')]
    procedure Language()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure FormatRegion()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Preview()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PrintOnlyIfDetail()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure NewPagePerRecord()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure UseRequestForm()
    begin
    end;
}

report 54096 "MNC RMN RO var"
{
    var
        [Obsolete('x', '1.0')]
        Language: Integer;
        [Obsolete('x', '1.0')]
        FormatRegion: Integer;
        [Obsolete('x', '1.0')]
        Preview: Integer;
        [Obsolete('x', '1.0')]
        PrintOnlyIfDetail: Integer;
        [Obsolete('x', '1.0')]
        NewPagePerRecord: Integer;
        [Obsolete('x', '1.0')]
        UseRequestForm: Integer;
}

report 54097 "MNC RMN RO first"
{
    [Obsolete('x', '1.0')]
    procedure Language()
    begin
    end;

    procedure Language(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure FormatRegion()
    begin
    end;

    procedure FormatRegion(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Preview()
    begin
    end;

    procedure Preview(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PrintOnlyIfDetail()
    begin
    end;

    procedure PrintOnlyIfDetail(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure NewPagePerRecord()
    begin
    end;

    procedure NewPagePerRecord(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure UseRequestForm()
    begin
    end;

    procedure UseRequestForm(B: Boolean)
    begin
    end;
}

report 54098 "MNC RMN RO second"
{
    procedure Language()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Language(B: Boolean)
    begin
    end;

    procedure FormatRegion()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure FormatRegion(B: Boolean)
    begin
    end;

    procedure Preview()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Preview(B: Boolean)
    begin
    end;

    procedure PrintOnlyIfDetail()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure PrintOnlyIfDetail(B: Boolean)
    begin
    end;

    procedure NewPagePerRecord()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure NewPagePerRecord(B: Boolean)
    begin
    end;

    procedure UseRequestForm()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure UseRequestForm(B: Boolean)
    begin
    end;
}

xmlport 54099 "MNC RMN XO proc"
{
    [Obsolete('x', '1.0')]
    procedure FieldDelimiter()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure FieldSeparator()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure ImportFile()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure RecordSeparator()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure TableSeparator()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure TextEncoding()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Destination()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Filename()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Source()
    begin
    end;
}

xmlport 54100 "MNC RMN XO var"
{
    var
        [Obsolete('x', '1.0')]
        FieldDelimiter: Integer;
        [Obsolete('x', '1.0')]
        FieldSeparator: Integer;
        [Obsolete('x', '1.0')]
        ImportFile: Integer;
        [Obsolete('x', '1.0')]
        RecordSeparator: Integer;
        [Obsolete('x', '1.0')]
        TableSeparator: Integer;
        [Obsolete('x', '1.0')]
        TextEncoding: Integer;
        [Obsolete('x', '1.0')]
        Destination: Integer;
        [Obsolete('x', '1.0')]
        Filename: Integer;
        [Obsolete('x', '1.0')]
        Source: Integer;
}

xmlport 54101 "MNC RMN XO first"
{
    [Obsolete('x', '1.0')]
    procedure FieldDelimiter()
    begin
    end;

    procedure FieldDelimiter(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure FieldSeparator()
    begin
    end;

    procedure FieldSeparator(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure ImportFile()
    begin
    end;

    procedure ImportFile(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure RecordSeparator()
    begin
    end;

    procedure RecordSeparator(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure TableSeparator()
    begin
    end;

    procedure TableSeparator(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure TextEncoding()
    begin
    end;

    procedure TextEncoding(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Destination()
    begin
    end;

    procedure Destination(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Filename()
    begin
    end;

    procedure Filename(B: Boolean)
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Source()
    begin
    end;

    procedure Source(B: Boolean)
    begin
    end;
}

xmlport 54102 "MNC RMN XO second"
{
    procedure FieldDelimiter()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure FieldDelimiter(B: Boolean)
    begin
    end;

    procedure FieldSeparator()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure FieldSeparator(B: Boolean)
    begin
    end;

    procedure ImportFile()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure ImportFile(B: Boolean)
    begin
    end;

    procedure RecordSeparator()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure RecordSeparator(B: Boolean)
    begin
    end;

    procedure TableSeparator()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure TableSeparator(B: Boolean)
    begin
    end;

    procedure TextEncoding()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure TextEncoding(B: Boolean)
    begin
    end;

    procedure Destination()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Destination(B: Boolean)
    begin
    end;

    procedure Filename()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Filename(B: Boolean)
    begin
    end;

    procedure Source()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure Source(B: Boolean)
    begin
    end;
}

table 54103 "MNC RMN TO proc"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    [Obsolete('x', '1.0')]
    procedure ALIsEmpty()
    begin
    end;
}

table 54104 "MNC RMN TO var"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        [Obsolete('x', '1.0')]
        ALIsEmpty: Integer;
}

table 54105 "MNC RMN TO first"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    [Obsolete('x', '1.0')]
    procedure ALIsEmpty()
    begin
    end;

    procedure ALIsEmpty(B: Boolean)
    begin
    end;
}

table 54106 "MNC RMN TO second"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    procedure ALIsEmpty()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure ALIsEmpty(B: Boolean)
    begin
    end;
}

query 54107 "MNC RMN QO proc"
{
    elements
    {
        dataitem(D; "MNC RMN Row")
        {
            column(Id; Id) { }
        }
    }

    [Obsolete('x', '1.0')]
    procedure ALTopNumberOfRowsToReturn()
    begin
    end;
}

query 54108 "MNC RMN QO var"
{
    elements
    {
        dataitem(D; "MNC RMN Row")
        {
            column(Id; Id) { }
        }
    }

    var
        [Obsolete('x', '1.0')]
        ALTopNumberOfRowsToReturn: Integer;
}

query 54109 "MNC RMN QO first"
{
    elements
    {
        dataitem(D; "MNC RMN Row")
        {
            column(Id; Id) { }
        }
    }

    [Obsolete('x', '1.0')]
    procedure ALTopNumberOfRowsToReturn()
    begin
    end;

    procedure ALTopNumberOfRowsToReturn(B: Boolean)
    begin
    end;
}

query 54110 "MNC RMN QO second"
{
    elements
    {
        dataitem(D; "MNC RMN Row")
        {
            column(Id; Id) { }
        }
    }

    procedure ALTopNumberOfRowsToReturn()
    begin
    end;

    [Obsolete('x', '1.0')]
    procedure ALTopNumberOfRowsToReturn(B: Boolean)
    begin
    end;
}

page 54111 "MNC RMN PO forms"
{
    layout
    {
    }

    [Obsolete]
    procedure Editable()
    begin
    end;

    [NonDebuggable]
    [Obsolete('x')]
    local procedure LookupMode()
    begin
    end;

    [Obsolete('x')]
    [IntegrationEvent(false, false)]
    local procedure PageCaption()
    begin
    end;

    [obsolete('')]
    procedure PromptMode(I: Integer)
    begin
    end;
}

report 54112 "MNC RMN RQO"
{
    requestpage
    {
        layout
        {
        }

        [Obsolete('x', '1.0')]
        procedure Editable()
        begin
        end;
    
        [Obsolete('x', '1.0')]
        procedure LookupMode()
        begin
        end;
    
        procedure LookupMode(B: Boolean)
        begin
        end;
    
        var
            [Obsolete('x')]
            PageCaption: Integer;
    }
}

xmlport 54113 "MNC RMN XQO"
{
    requestpage
    {
        layout
        {
        }

        [Obsolete('x', '1.0')]
        procedure Editable()
        begin
        end;
    
        [Obsolete('x', '1.0')]
        procedure LookupMode()
        begin
        end;
    
        procedure LookupMode(B: Boolean)
        begin
        end;
    
        var
            [Obsolete('x')]
            PageCaption: Integer;
    }
}
