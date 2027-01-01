table 94395 "ASN Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(2; "Line No."; Integer) { }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            var
                Hook: Codeunit "ASN Row Hook";
                Command: Text;
            begin
                Command := Hook.TakeField();
                if Command = 'ERR0' then
                    Error('');
                if Command <> '' then
                    Apply(Rec, Command);
            end;
        }
        field(4; Tag; Code[10]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    procedure Put(No: Integer; NewName: Text[30]; NewTag: Code[10])
    var
        Other: Record "ASN Row";
    begin
        Other.Init();
        Other."Line No." := No;
        Other.Name := NewName;
        Other.Tag := NewTag;
        Other.Insert();
    end;

    procedure Drop(No: Integer)
    var
        Other: Record "ASN Row";
    begin
        Other.Get(No);
        Other.Delete();
    end;

    procedure Apply(var Current: Record "ASN Row"; Command: Text)
    var
        No: Integer;
    begin
        case Command of
            'FINDSET':
                Current.FindSet();
            'FINDLAST':
                Current.FindLast();
            'GET14':
                Current.Get(14000);
            'NEXT':
                Current.Next();
            'DELCUR':
                Current.Delete();
            'LOAD':
                begin
                    Put(10000, 'l1', 'X');
                    Put(20000, 'l2', 'X');
                end;
            else begin
                Evaluate(No, Command.Substring(4));
                if Command.StartsWith('INS') then
                    Put(No, 'i', 'X')
                else
                    Drop(No);
            end;
        end;
    end;
}
