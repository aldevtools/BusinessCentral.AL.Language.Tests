// Suffix T: NamespacePrefix = '' on the table element only. E: on every node below the root. O: nowhere.
// D: as T with UseDefaultNamespace = true. Q: as T with a "" entry in Namespaces.
xmlport 66881 "LT NZ Fields T"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(First; Req.T) { MinOccurs = Zero; }
            fieldelement(Num; Req.N) { MinOccurs = Zero; }
            fieldelement(Day; Req.D) { MinOccurs = Zero; }
            fieldelement(Mid; Req.M) { }
            fieldelement(Last; Req.L) { MinOccurs = Zero; }
        } } }
}

xmlport 66882 "LT NZ Fields E"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(First; Req.T) { MinOccurs = Zero; NamespacePrefix = ''; }
            fieldelement(Num; Req.N) { MinOccurs = Zero; NamespacePrefix = ''; }
            fieldelement(Day; Req.D) { MinOccurs = Zero; NamespacePrefix = ''; }
            fieldelement(Mid; Req.M) { NamespacePrefix = ''; }
            fieldelement(Last; Req.L) { MinOccurs = Zero; NamespacePrefix = ''; }
        } } }
}

xmlport 66883 "LT NZ Fields D"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false;
    DefaultNamespace = 'urn:lt-nz-d'; UseDefaultNamespace = true;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(First; Req.T) { MinOccurs = Zero; }
            fieldelement(Num; Req.N) { MinOccurs = Zero; }
            fieldelement(Day; Req.D) { MinOccurs = Zero; }
            fieldelement(Mid; Req.M) { }
            fieldelement(Last; Req.L) { MinOccurs = Zero; }
        } } }
}

xmlport 66884 "LT NZ Fields Q"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = "" = 'urn:lt-nz-e', p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(First; Req.T) { MinOccurs = Zero; }
            fieldelement(Num; Req.N) { MinOccurs = Zero; }
            fieldelement(Day; Req.D) { MinOccurs = Zero; }
            fieldelement(Mid; Req.M) { }
            fieldelement(Last; Req.L) { MinOccurs = Zero; }
        } } }
}

xmlport 66885 "LT NZ Texts T"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            textelement(Filled) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Filled := 'x'; end; }
            textelement(Empty) { MinOccurs = Zero; }
            textelement(Skipped) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; }
            textelement(Box) { MinOccurs = Zero; textelement(Inner) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Inner := 'i'; end; } }
            textelement(EmptyBox) { MinOccurs = Zero; textelement(Gone) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; } }
        } } }
}

xmlport 66886 "LT NZ Texts E"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            textelement(Filled) { NamespacePrefix = ''; MinOccurs = Zero; trigger OnBeforePassVariable() begin Filled := 'x'; end; }
            textelement(Empty) { NamespacePrefix = ''; MinOccurs = Zero; }
            textelement(Skipped) { NamespacePrefix = ''; MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; }
            textelement(Box) { NamespacePrefix = ''; MinOccurs = Zero; textelement(Inner) { NamespacePrefix = ''; MinOccurs = Zero; trigger OnBeforePassVariable() begin Inner := 'i'; end; } }
            textelement(EmptyBox) { NamespacePrefix = ''; MinOccurs = Zero; textelement(Gone) { NamespacePrefix = ''; MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; } }
        } } }
}

xmlport 66887 "LT NZ Texts O"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once;
            textelement(Filled) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Filled := 'x'; end; }
            textelement(Empty) { MinOccurs = Zero; }
            textelement(Skipped) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; }
            textelement(Box) { MinOccurs = Zero; textelement(Inner) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Inner := 'i'; end; } }
            textelement(EmptyBox) { MinOccurs = Zero; textelement(Gone) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; } }
        } } }
}

xmlport 66888 "LT NZ Texts D"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false;
    DefaultNamespace = 'urn:lt-nz-d'; UseDefaultNamespace = true;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            textelement(Filled) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Filled := 'x'; end; }
            textelement(Empty) { MinOccurs = Zero; }
            textelement(Skipped) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; }
            textelement(Box) { MinOccurs = Zero; textelement(Inner) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Inner := 'i'; end; } }
            textelement(EmptyBox) { MinOccurs = Zero; textelement(Gone) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; } }
        } } }
}

xmlport 66889 "LT NZ Texts Q"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = "" = 'urn:lt-nz-e', p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            textelement(Filled) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Filled := 'x'; end; }
            textelement(Empty) { MinOccurs = Zero; }
            textelement(Skipped) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; }
            textelement(Box) { MinOccurs = Zero; textelement(Inner) { MinOccurs = Zero; trigger OnBeforePassVariable() begin Inner := 'i'; end; } }
            textelement(EmptyBox) { MinOccurs = Zero; textelement(Gone) { MinOccurs = Zero; trigger OnBeforePassVariable() begin currXMLport.Skip(); end; } }
        } } }
}

xmlport 66890 "LT NZ Nested T"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(Id; Req.Id) { }
            tableelement(Sub; "LT NZ Sub") { MinOccurs = Zero; LinkTable = Req; LinkFields = Id = field(Id);
                fieldelement(No; Sub.No) { }
                fieldelement(V; Sub.V) { MinOccurs = Zero; }
            }
        } } }
}

xmlport 66891 "LT NZ Nested E"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(Id; Req.Id) { NamespacePrefix = ''; }
            tableelement(Sub; "LT NZ Sub") { NamespacePrefix = ''; MinOccurs = Zero; LinkTable = Req; LinkFields = Id = field(Id);
                fieldelement(No; Sub.No) { NamespacePrefix = ''; }
                fieldelement(V; Sub.V) { NamespacePrefix = ''; MinOccurs = Zero; }
            }
        } } }
}

xmlport 66892 "LT NZ Nested D"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false;
    DefaultNamespace = 'urn:lt-nz-d'; UseDefaultNamespace = true;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(Id; Req.Id) { }
            tableelement(Sub; "LT NZ Sub") { MinOccurs = Zero; LinkTable = Req; LinkFields = Id = field(Id);
                fieldelement(No; Sub.No) { }
                fieldelement(V; Sub.V) { MinOccurs = Zero; }
            }
        } } }
}

xmlport 66893 "LT NZ Nested Q"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = "" = 'urn:lt-nz-e', p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Req; "LT NZ Row") { MaxOccurs = Once; NamespacePrefix = '';
            fieldelement(Id; Req.Id) { }
            tableelement(Sub; "LT NZ Sub") { MinOccurs = Zero; LinkTable = Req; LinkFields = Id = field(Id);
                fieldelement(No; Sub.No) { }
                fieldelement(V; Sub.V) { MinOccurs = Zero; }
            }
        } } }
}

xmlport 66894 "LT NZ Under Root T"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Sub; "LT NZ Sub") { MinOccurs = Zero; NamespacePrefix = '';
            fieldelement(No; Sub.No) { }
            fieldelement(V; Sub.V) { MinOccurs = Zero; }
        } } }
}

xmlport 66895 "LT NZ Under Root E"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false; UseDefaultNamespace = false;
    Namespaces = p = 'urn:lt-nz';
    schema { textelement(Root) { NamespacePrefix = 'p';
        tableelement(Sub; "LT NZ Sub") { MinOccurs = Zero; NamespacePrefix = '';
            fieldelement(No; Sub.No) { NamespacePrefix = ''; }
            fieldelement(V; Sub.V) { NamespacePrefix = ''; MinOccurs = Zero; }
        } } }
}
