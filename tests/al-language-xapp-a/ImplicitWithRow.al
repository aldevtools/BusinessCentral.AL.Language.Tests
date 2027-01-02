// A page, OnRun and a report of an app that does not know the table extension of ImplicitWithUnknownApp.al (al-language),
// which has procedures with the names these objects call without a record.
// local object: its bare names are under test
table 94726 "XA ImplWith Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Result; Text[100]) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }
}

// local object: its bare names are under test
codeunit 94726 "XA ImplWith Code"
{
    TableNo = "XA ImplWith Row";

    trigger OnRun()
    begin
        case Rec.Result of
            'call':
                Rec.Result := Describe();
            'no parentheses':
                Rec.Result := Describe;
            'system function':
                Rec.Result := Format(Random(1));
        end;
    end;

    local procedure Describe(): Text
    begin
        exit('own');
    end;
}

// local object: its bare names are under test
page 94726 "XA ImplWith Page"
{
    SourceTable = "XA ImplWith Row";

    procedure Ask(Form: Text): Text
    begin
        case Form of
            'call':
                exit(Describe());
            'no parentheses':
                exit(Describe);
            'system function':
                exit(Format(Random(1)));
        end;
    end;

    local procedure Describe(): Text
    begin
        exit('own');
    end;
}

// local object: its bare names are under test
report 94726 "XA ImplWith Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "XA ImplWith Row")
        {
            trigger OnAfterGetRecord()
            var
                Answer: Text;
            begin
                case Form of
                    'call':
                        Answer := Describe();
                    'no parentheses':
                        Answer := Describe;
                    'system function':
                        Answer := Format(Random(1));
                end;
                Error(Answer);
            end;
        }
    }

    procedure SetForm(NewForm: Text)
    begin
        Form := NewForm;
    end;

    local procedure Describe(): Text
    begin
        exit('own');
    end;

    var
        Form: Text;
}
