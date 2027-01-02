// Objects of an app with the feature NoImplicitWith, called by ImplicitWithFeatureOff.al (al-language): a bare name that the
// record and the object both have.

// local object: its bare names are under test
table 94621 "XD ImplFeat Row"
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

    procedure Both(): Text
    begin
        exit('table');
    end;

    procedure Abs(Value: Integer): Integer
    begin
        exit(1000);
    end;

    local procedure Hidden(): Text
    begin
        exit('table');
    end;
}

// local object: its bare names are under test
table 94622 "XD ImplFeat Other"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }

    procedure OfOther(): Text
    begin
        exit('other');
    end;
}

// local object: its bare names are under test
codeunit 94621 "XD ImplFeat Code"
{
    TableNo = "XD ImplFeat Row";

    trigger OnRun()
    var
        Other: Record "XD ImplFeat Other";
        Form: Text;
    begin
        Form := Rec.Result;
        case Form of
            'call':
                Rec.Result := Both();
            'no parentheses':
                Rec.Result := Both;
            'built-in':
                Rec.Result := Format(Count());
            'system function':
                Rec.Result := Format(Abs(5));
            'hidden':
                Rec.Result := Hidden();
            'hidden only':
                Rec.Result := Hidden;
            'with':
                with Other do
                    Rec.Result := OfOther();
        end;
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    local procedure Hidden(): Text
    begin
        exit('own');
    end;

    local procedure OfOther(): Text
    begin
        exit('own');
    end;
}

// local object: its bare names are under test
page 94621 "XD ImplFeat Page"
{
    SourceTable = "XD ImplFeat Row";

    procedure Ask(Form: Text): Text
    var
        Other: Record "XD ImplFeat Other";
    begin
        case Form of
            'call':
                exit(Both());
            'no parentheses':
                exit(Both);
            'built-in':
                exit(Format(Count()));
            'system function':
                exit(Format(Abs(5)));
            'hidden':
                exit(Hidden());
            'hidden only':
                exit(Hidden);
            'with':
                with Other do
                    exit(OfOther());
        end;
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    local procedure Hidden(): Text
    begin
        exit('own');
    end;

    local procedure OfOther(): Text
    begin
        exit('own');
    end;
}

// local object: its bare names are under test
page 94622 "XD ImplFeat Base"
{
    SourceTable = "XD ImplFeat Row";
}

// local object: its bare names are under test
pageextension 94621 "XD ImplFeat Page Ext" extends "XD ImplFeat Base"
{
    procedure Ask(Form: Text): Text
    var
        Other: Record "XD ImplFeat Other";
    begin
        case Form of
            'call':
                exit(Both());
            'no parentheses':
                exit(Both);
            'built-in':
                exit(Format(Count()));
            'system function':
                exit(Format(Abs(5)));
            'hidden':
                exit(Hidden());
            'hidden only':
                exit(Hidden);
            'with':
                with Other do
                    exit(OfOther());
        end;
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    local procedure Hidden(): Text
    begin
        exit('own');
    end;

    local procedure OfOther(): Text
    begin
        exit('own');
    end;
}

// local object: its bare names are under test
report 94621 "XD ImplFeat Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "XD ImplFeat Row")
        {
            trigger OnAfterGetRecord()
            begin
                Error(Both());
            end;
        }
    }

    local procedure Both(): Text
    begin
        exit('own');
    end;
}

#pragma implicitwith enable
// local object: its bare names are under test
page 94623 "XD ImplFeat Pragma"
{
    SourceTable = "XD ImplFeat Row";

    procedure Ask(): Text
    begin
        exit(Both());
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;
}
