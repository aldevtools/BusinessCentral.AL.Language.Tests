// @depends
// @expect AL0754 | The 'MNC RMN Last' already defines a built-in member called 'Editable'. Choose another name for Method 'Editable', or it might cause runtime issues.
// Where the names of 6740 to 6746 compile (al-runner issue 12387): in a codeunit, an interface and the extension objects, in an
// object kind they do not belong to, as a parameter, local variable, control, action, field, column, nested data item or xmlport
// node, and `PromptMode` in a request page. The one error expected is the last page, which shows that the check ran.
table 54114 "MNC RMN Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
}

codeunit 54115 "MNC RMN Cu all"
{
    procedure Editable()
    begin
    end;

    procedure PageCaption()
    begin
    end;

    procedure Language()
    begin
    end;

    procedure Preview()
    begin
    end;

    procedure NewPagePerRecord()
    begin
    end;

    procedure FieldDelimiter()
    begin
    end;

    procedure ImportFile()
    begin
    end;

    procedure TableSeparator()
    begin
    end;

    procedure Destination()
    begin
    end;

    procedure Source()
    begin
    end;

    procedure ALTopNumberOfRowsToReturn()
    begin
    end;

    var
        LookupMode: Boolean;
        PromptMode: Boolean;
        FormatRegion: Boolean;
        PrintOnlyIfDetail: Boolean;
        UseRequestForm: Boolean;
        FieldSeparator: Boolean;
        RecordSeparator: Boolean;
        TextEncoding: Boolean;
        Filename: Boolean;
        ALIsEmpty: Boolean;
}

interface "MNC RMN If"
{
    procedure Editable();
    procedure LookupMode();
    procedure PageCaption();
    procedure PromptMode();
    procedure Language();
    procedure FormatRegion();
    procedure Preview();
    procedure PrintOnlyIfDetail();
    procedure NewPagePerRecord();
    procedure UseRequestForm();
    procedure FieldDelimiter();
    procedure FieldSeparator();
    procedure ImportFile();
    procedure RecordSeparator();
    procedure TableSeparator();
    procedure TextEncoding();
    procedure Destination();
    procedure Filename();
    procedure Source();
    procedure ALIsEmpty();
    procedure ALTopNumberOfRowsToReturn();
}

page 54116 "MNC RMN Base P"
{
    layout
    {
    }

    procedure Foo()
    begin
    end;

    procedure FormatRegion()
    begin
    end;

    procedure PrintOnlyIfDetail()
    begin
    end;

    procedure UseRequestForm()
    begin
    end;

    procedure FieldSeparator()
    begin
    end;

    procedure RecordSeparator()
    begin
    end;

    procedure TextEncoding()
    begin
    end;

    procedure Filename()
    begin
    end;

    procedure ALIsEmpty()
    begin
    end;

    var
        Language: Boolean;
        Preview: Boolean;
        NewPagePerRecord: Boolean;
        FieldDelimiter: Boolean;
        ImportFile: Boolean;
        TableSeparator: Boolean;
        Destination: Boolean;
        Source: Boolean;
        ALTopNumberOfRowsToReturn: Boolean;
}

report 54117 "MNC RMN Base R"
{
    dataset
    {
        dataitem(D; "MNC RMN Row") { }
    }
}

pageextension 54118 "MNC RMN Base P Ext" extends "MNC RMN Base P"
{
    procedure Editable()
    begin
    end;

    procedure PageCaption()
    begin
    end;

    var
        LookupMode: Boolean;
        PromptMode: Boolean;
}

reportextension 54119 "MNC RMN Base R Ext" extends "MNC RMN Base R"
{
    procedure Language()
    begin
    end;

    procedure PrintOnlyIfDetail()
    begin
    end;

    procedure UseRequestForm()
    begin
    end;

    var
        FormatRegion: Boolean;
        NewPagePerRecord: Boolean;
}

tableextension 54120 "MNC RMN Row Ext" extends "MNC RMN Row"
{
    procedure ALIsEmpty()
    begin
    end;

    var
        Foo: Boolean;
}

report 54121 "MNC RMN Other R"
{
    procedure Editable()
    begin
    end;

    procedure PageCaption()
    begin
    end;

    procedure FieldDelimiter()
    begin
    end;

    procedure ImportFile()
    begin
    end;

    procedure TableSeparator()
    begin
    end;

    procedure Destination()
    begin
    end;

    procedure Source()
    begin
    end;

    procedure ALTopNumberOfRowsToReturn()
    begin
    end;

    var
        LookupMode: Boolean;
        PromptMode: Boolean;
        FieldSeparator: Boolean;
        RecordSeparator: Boolean;
        TextEncoding: Boolean;
        Filename: Boolean;
        ALIsEmpty: Boolean;
}

xmlport 54122 "MNC RMN Other X"
{
    procedure Editable()
    begin
    end;

    procedure PageCaption()
    begin
    end;

    procedure Language()
    begin
    end;

    procedure Preview()
    begin
    end;

    procedure NewPagePerRecord()
    begin
    end;

    procedure ALIsEmpty()
    begin
    end;

    var
        LookupMode: Boolean;
        PromptMode: Boolean;
        FormatRegion: Boolean;
        PrintOnlyIfDetail: Boolean;
        UseRequestForm: Boolean;
        ALTopNumberOfRowsToReturn: Boolean;
}

table 54123 "MNC RMN Other T"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    procedure Editable()
    begin
    end;

    procedure PageCaption()
    begin
    end;

    procedure Language()
    begin
    end;

    procedure Preview()
    begin
    end;

    procedure NewPagePerRecord()
    begin
    end;

    procedure FieldDelimiter()
    begin
    end;

    procedure ImportFile()
    begin
    end;

    procedure TableSeparator()
    begin
    end;

    procedure Destination()
    begin
    end;

    procedure Source()
    begin
    end;

    var
        LookupMode: Boolean;
        PromptMode: Boolean;
        FormatRegion: Boolean;
        PrintOnlyIfDetail: Boolean;
        UseRequestForm: Boolean;
        FieldSeparator: Boolean;
        RecordSeparator: Boolean;
        TextEncoding: Boolean;
        Filename: Boolean;
        ALTopNumberOfRowsToReturn: Boolean;
}

query 54124 "MNC RMN Other Q"
{
    elements
    {
        dataitem(D; "MNC RMN Row")
        {
            column(Id; Id) { }
        }
    }

    procedure Editable()
    begin
    end;

    procedure PageCaption()
    begin
    end;

    procedure Language()
    begin
    end;

    procedure Preview()
    begin
    end;

    procedure NewPagePerRecord()
    begin
    end;

    procedure FieldDelimiter()
    begin
    end;

    procedure ImportFile()
    begin
    end;

    procedure TableSeparator()
    begin
    end;

    procedure Destination()
    begin
    end;

    procedure Source()
    begin
    end;

    var
        LookupMode: Boolean;
        PromptMode: Boolean;
        FormatRegion: Boolean;
        PrintOnlyIfDetail: Boolean;
        UseRequestForm: Boolean;
        FieldSeparator: Boolean;
        RecordSeparator: Boolean;
        TextEncoding: Boolean;
        Filename: Boolean;
        ALIsEmpty: Boolean;
}

page 54125 "MNC RMN Local"
{
    layout
    {
    }

    procedure Foo(Editable: Integer)
    var
        LookupMode: Integer;
        PageCaption: Integer;
        PromptMode: Integer;
    begin
    end;

    procedure EditableX()
    begin
    end;

    procedure "Editable "()
    begin
    end;
}

page 54126 "MNC RMN Controls"
{
    SourceTable = "MNC RMN Row";

    layout
    {
        area(Content)
        {
            field(Editable; Rec.Id) { ApplicationArea = All; }
            group(LookupMode) { }
            field(PageCaption; 1) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PromptMode) { ApplicationArea = All; }
        }
    }
}

table 54127 "MNC RMN Field"
{
    fields
    {
        field(1; ALIsEmpty; Integer) { }
    }
}

report 54128 "MNC RMN Nested"
{
    dataset
    {
        dataitem(D; "MNC RMN Row")
        {
            column(Language; Id) { }
            column(Preview; Id) { }
            dataitem(FormatRegion; "MNC RMN Row") { }
            dataitem(PrintOnlyIfDetail; "MNC RMN Row") { }
            dataitem(NewPagePerRecord; "MNC RMN Row") { }
            dataitem(UseRequestForm; "MNC RMN Row") { }
        }
    }
}

query 54129 "MNC RMN Nested Q"
{
    elements
    {
        dataitem(D; "MNC RMN Row")
        {
            column(Id; Id) { }
            dataitem(ALTopNumberOfRowsToReturn; "MNC RMN Row")
            {
                DataItemLink = Id = D.Id;
                column(Id2; Id) { }
            }
        }
    }
}

xmlport 54130 "MNC RMN Nodes"
{
    schema
    {
        textelement(Source)
        {
            textattribute(TextEncoding) { }
            textelement(Filename) { }
            tableelement(Destination; "MNC RMN Row") { }
        }
    }
}

report 54131 "MNC RMN R ReqPage"
{
    requestpage
    {
        layout
        {
        }

        procedure PromptMode()
        begin
        end;
    
        procedure Source()
        begin
        end;
    
        var
            Language: Boolean;
    }
}

xmlport 54132 "MNC RMN X ReqPage"
{
    requestpage
    {
        layout
        {
        }

        procedure PromptMode()
        begin
        end;
    
        procedure Source()
        begin
        end;
    
        var
            Language: Boolean;
    }
}

page 54133 "MNC RMN Last"
{
    layout
    {
    }

    procedure Editable()
    begin
    end;
}
