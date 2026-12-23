// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-validate-method
// Scope: in-scope
// Fixtures used: own objects 72530..72533

// Fixtures of XRecViewFieldRefTests.al: a table whose field triggers write the view through xRec, a table extension with
//   one more such field, and a SingleInstance codeunit that says what to write.
// local object: the field triggers of these objects are what the tests check.

table 72530 "XFV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
        field(3; Chain; Integer)
        {
            trigger OnValidate()
            var
                Mode: Codeunit "XFV Mode";
            begin
                case Mode.Writer() of
                    'xRec SetRange':
                        xRec.SetRange(V, 'ZZ');
                    'xRec SetFilter':
                        xRec.SetFilter(V, 'A*|Z*');
                    'xRec SetCurrentKey':
                        xRec.SetCurrentKey(V);
                    'xRec SetView':
                        xRec.SetView('SORTING(V) ORDER(Descending) WHERE(V=FILTER(ZZ|AA))');
                    'xRec SetAscending':
                        xRec.SetAscending(K, false);
                    'xRec MarkedOnly':
                        begin
                            xRec.Mark(true);
                            xRec.MarkedOnly(true);
                        end;
                    'xRec FilterGroup':
                        begin
                            xRec.FilterGroup(2);
                            xRec.SetRange(V, 'ZZ');
                        end;
                    'Rec SetRange':
                        Rec.SetRange(V, 'ZZ');
                end;
                Mode.SetSeen('Rec[' + Rec.GetFilters() + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending()) + '|' + Format(Rec.FilterGroup()) + '|' + Format(Rec.MarkedOnly()) + '] xRec[' + xRec.GetFilters() + '|' + xRec.CurrentKey() + '|' + Format(xRec.Ascending()) + '|' + Format(xRec.FilterGroup()) + '|' + Format(xRec.MarkedOnly()) + ']');
            end;
        }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
        key(VKey; V) { }
    }
}

tableextension 72531 "XFV Row Ext" extends "XFV Row"
{
    fields
    {
        field(72531; ExtChain; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Mode: Codeunit "XFV Mode";
            begin
                if Mode.Writer() = 'xRec SetRange' then
                    xRec.SetRange(V, 'ZZ');
                Mode.SetSeen('Rec[' + Rec.GetFilters() + '] xRec[' + xRec.GetFilters() + ']');
            end;
        }
    }
}

codeunit 72532 "XFV Mode"
{
    SingleInstance = true;

    var
        CurrWriter: Text;
        CurrSeen: Text;

    procedure Arm(NewWriter: Text)
    begin
        CurrWriter := NewWriter;
        CurrSeen := 'trigger did not run';
    end;

    procedure Writer(): Text
    begin
        exit(CurrWriter);
    end;

    procedure SetSeen(NewSeen: Text)
    begin
        CurrSeen := NewSeen;
    end;

    procedure Seen(): Text
    begin
        exit(CurrSeen);
    end;
}
