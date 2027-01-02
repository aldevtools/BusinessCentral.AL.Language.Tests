// N: no Namespaces at all, NamespacePrefix = '' on every node below the root.
xmlport 66902 "LT NZ Import N"
{
    Direction = Import; Format = Xml; Encoding = UTF8; UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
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

// P: only p is declared, '' on the table element only. Every element below it is optional.
xmlport 66903 "LT NZ Import P"
{
    Direction = Import; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';

    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'p';
            tableelement(Req; "LT NZ Row")
            {
                MaxOccurs = Once;
                NamespacePrefix = '';
                textelement(Leaf) { MinOccurs = Zero; }
                textelement(Box) { MinOccurs = Zero; textelement(Inner) { MinOccurs = Zero; } }
            }
        }
    }
}
