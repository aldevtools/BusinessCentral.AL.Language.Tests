// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Fixtures used: table LT XN1 Buf (LTXN1Buf.Table.al), codeunit 69523 "LT XNR Log"; read by codeunit 69522 "LT XNR Tests"
// Ports for the namespace prefix imports (Direction = Both) (aldevtools/BusinessCentral.AL.Runner#12531). The comment above a port names what it varies.
// BC versions: 27-29

// NoDefaultNs, BlankEntry, 0Pfx, RootBare, BareAndNamed
xmlport 69567 "LT XNR Imp 27"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e';
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(Eo)
            {
                trigger OnBeforePassVariable()
                begin
                    Eo := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Eo', Eo);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, 1Pfx, Text, Layout, 1x11111
xmlport 69568 "LT XNR Imp 28"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, 1Pfx, Text, Layout, 1xo1111
xmlport 69569 "LT XNR Imp 29"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, 1Pfx, Text, Layout, ox1oooo
xmlport 69570 "LT XNR Imp 30"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, 1Pfx, Text, Layout, oxo1ooo
xmlport 69571 "LT XNR Imp 31"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, 2Pfx, Uri12Same, Text, Layout, 1x11111
xmlport 69572 "LT XNR Imp 32"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, BlankEntry, 1Pfx, Text, Layout, 1111111
xmlport 69573 "LT XNR Imp 33"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, BlankEntry, 1Pfx, Text, Layout, 1x1o111
xmlport 69574 "LT XNR Imp 34"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, BlankEntry, 1Pfx, Text, Layout, oxooo1o
xmlport 69575 "LT XNR Imp 35"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// NoDefaultNs, BlankEntry, 1Pfx, Uri1AsBlank, Text, Layout, o1ooooo
xmlport 69576 "LT XNR Imp 36"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:e';
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUnused, 1Pfx, Uri1AsDefault, Text, Layout, o1ooooo
xmlport 69577 "LT XNR Imp 37"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:d'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = false;
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, 1Pfx, Text, Layout, 1111111
xmlport 69578 "LT XNR Imp 38"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, 1Pfx, Text, Layout, o1ooooo
xmlport 69579 "LT XNR Imp 39"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, 1Pfx, Text, Layout, oxooooo
xmlport 69580 "LT XNR Imp 40"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, 1Pfx, Uri1AsDefault, Text, Layout, o1ooooo
xmlport 69581 "LT XNR Imp 41"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:d'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, 2Pfx, Uri12Same, Text, Layout, 1x11111
xmlport 69582 "LT XNR Imp 42"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, BlankEntry, 1Pfx, Table, Layout, 1x11111
xmlport 69583 "LT XNR Imp 43"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        tableelement(Root; "LT XN1 Buf")
        {
            NamespacePrefix = 'ns1'; AutoSave = false;
            fieldelement(RK; Root.Id)
            {
                NamespacePrefix = 'ns1';
                trigger OnAfterAssignField()
                begin
                    Log.Add('RK', Format(Root.Id));
                end;
            }
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, BlankEntry, 1Pfx, Text, Layout, 1xooooo
xmlport 69584 "LT XNR Imp 44"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, BlankEntry, 1Pfx, Text, Layout, o1ooooo
xmlport 69585 "LT XNR Imp 45"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// DefaultNsUsed, BlankEntry, 1Pfx, Uri1AsBlank, Text, Layout, 1x11111
xmlport 69586 "LT XNR Imp 46"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:e'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(E)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                NamespacePrefix = 'ns1'; textelement(GT)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldelement(RF; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// GeneratedNs, 1Pfx, Text, Layout, o1ooooo
xmlport 69587 "LT XNR Imp 47"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                NamespacePrefix = 'ns1';
                trigger OnBeforePassVariable()
                begin
                    RA := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('RA', RA);
                end;
            }
            textelement(E)
            {
                trigger OnBeforePassVariable()
                begin
                    E := 'v';
                end;
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('E', E);
                end;
            }
            textelement(G)
            {
                textelement(GT)
                {
                    trigger OnBeforePassVariable()
                    begin
                        GT := 'v';
                    end;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('GT', GT);
                    end;
                }
            }
            tableelement(R; "LT XN1 Buf")
            {
                AutoSave = false; fieldelement(RF; R.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RF', Format(R.Id));
                    end;
                }
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}
