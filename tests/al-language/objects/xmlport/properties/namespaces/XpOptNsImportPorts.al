// Suffix T: NamespacePrefix = '' on the table element only. E: on every node below the root. O: nowhere.
xmlport 66896 "LT NZ Import T"
{
    Direction = Import; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = "" = 'urn:lt-nz-e', p = 'urn:lt-nz';

    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'p';
            tableelement(Req; "LT NZ Row")
            {
                MaxOccurs = Once;
                NamespacePrefix = '';
                fieldelement(Id; Req.Id) { }
                fieldelement(OptT; Req.T) { MinOccurs = Zero; }
                fieldelement(OptN; Req.N) { MinOccurs = Zero; }
                textelement(Leaf)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Seen += '[Leaf=' + Leaf + ']';
                    end;
                }
                textelement(Box)
                {
                    MinOccurs = Zero;
                    textelement(Inner)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignVariable()
                        begin
                            Seen += '[Inner=' + Inner + ']';
                        end;
                    }
                }
                tableelement(Sub; "LT NZ Sub")
                {
                    MinOccurs = Zero;
                    fieldelement(No; Sub.No) { }
                    fieldelement(V; Sub.V) { MinOccurs = Zero; }
                    trigger OnBeforeInsertRecord()
                    begin
                        Sub.Id := Req.Id;
                        Seen += '[Sub=' + Format(Sub.No) + ':' + Sub.V + ']';
                    end;
                }
                textelement(Tail)
                {
                    trigger OnAfterAssignVariable()
                    begin
                        Seen += '[Tail=' + Tail + ']';
                    end;
                }
                trigger OnBeforeInsertRecord()
                begin
                    Seen += '[Req=' + Format(Req.Id) + ':' + Req.T + ':' + Format(Req.N) + ']';
                end;
            }
        }
    }

    var
        Seen: Text;

    procedure Got(): Text
    begin
        exit(Seen);
    end;
}

xmlport 66897 "LT NZ Import E"
{
    Direction = Import; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = "" = 'urn:lt-nz-e', p = 'urn:lt-nz';

    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'p';
            tableelement(Req; "LT NZ Row")
            {
                MaxOccurs = Once;
                NamespacePrefix = '';
                fieldelement(Id; Req.Id) { NamespacePrefix = ''; }
                fieldelement(OptT; Req.T) { NamespacePrefix = ''; MinOccurs = Zero; }
                fieldelement(OptN; Req.N) { NamespacePrefix = ''; MinOccurs = Zero; }
                textelement(Leaf)
                {
                    NamespacePrefix = '';
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Seen += '[Leaf=' + Leaf + ']';
                    end;
                }
                textelement(Box)
                {
                    NamespacePrefix = '';
                    MinOccurs = Zero;
                    textelement(Inner)
                    {
                        NamespacePrefix = '';
                        MinOccurs = Zero;
                        trigger OnAfterAssignVariable()
                        begin
                            Seen += '[Inner=' + Inner + ']';
                        end;
                    }
                }
                tableelement(Sub; "LT NZ Sub")
                {
                    NamespacePrefix = '';
                    MinOccurs = Zero;
                    fieldelement(No; Sub.No) { NamespacePrefix = ''; }
                    fieldelement(V; Sub.V) { NamespacePrefix = ''; MinOccurs = Zero; }
                    trigger OnBeforeInsertRecord()
                    begin
                        Sub.Id := Req.Id;
                        Seen += '[Sub=' + Format(Sub.No) + ':' + Sub.V + ']';
                    end;
                }
                textelement(Tail)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignVariable()
                    begin
                        Seen += '[Tail=' + Tail + ']';
                    end;
                }
                trigger OnBeforeInsertRecord()
                begin
                    Seen += '[Req=' + Format(Req.Id) + ':' + Req.T + ':' + Format(Req.N) + ']';
                end;
            }
        }
    }

    var
        Seen: Text;

    procedure Got(): Text
    begin
        exit(Seen);
    end;
}
