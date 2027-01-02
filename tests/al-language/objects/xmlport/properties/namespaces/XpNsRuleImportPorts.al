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

// The ports below show the rule behind the answers: BC writes one XML schema per namespace prefix and checks the document against them.
// The comment is the port tree, name:prefix; the number is the place of the prefix in Namespaces, o = omitted, b = '', ta = table element, fi = field element.

// PrefixReturnsToRoot: Root:1(taLima3:2(taHotel4:1))
xmlport 69588 "LT XNR Imp 48"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = z_1 = 'urn:aa', a = 'urn:bb', data = 'urn:cc', v = 'urn:dd'; DefaultNamespace = 'urn:dflt'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'z_1'; textattribute(Alpha2)
            {
                NamespacePrefix = 'z_1';
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Alpha2', Alpha2);
                end;
            }
            tableelement(Lima3; "LT XN1 Buf")
            {
                NamespacePrefix = 'a'; AutoSave = false;
                tableelement(Hotel4; "LT XN1 Buf")
                {
                    NamespacePrefix = 'z_1'; AutoSave = false;
                }
            }
            trigger OnAfterAssignVariable()
            begin
                Log.Add('Root', Root);
            end;
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// PrefixReturnsToRoot, EqualUris: Root:2(Mike2:2(Golf3:5(Fox5:2)))
xmlport 69589 "LT XNR Imp 49"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:ee', a = 'urn:ee', xs2 = 'urn:ee', data = 'urn:ee', pq = 'urn:aa', Hdr = 'urn:ee';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'xs2'; textelement(Mike2)
            {
                NamespacePrefix = 'xs2'; textelement(Golf3)
                {
                    NamespacePrefix = 'Hdr'; textattribute(Fox4)
                    {
                        NamespacePrefix = 'Hdr';
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('Fox4', Fox4);
                        end;
                    }
                    textelement(Fox5)
                    {
                        NamespacePrefix = 'xs2'; textattribute(Fox6)
                        {
                            NamespacePrefix = 'data';
                            trigger OnAfterAssignVariable()
                            begin
                                Log.Add('Fox6', Fox6);
                            end;
                        }
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('Fox5', Fox5);
                        end;
                    }
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Golf3', Golf3);
                    end;
                }
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Mike2', Mike2);
                end;
            }
            trigger OnAfterAssignVariable()
            begin
                Log.Add('Root', Root);
            end;
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// PrefixReturnsBelowRoot: Root:1(Cargo2:3 taDelta3:2(fiCargo5:2 taCargo6:3) Mike7:3(Hotel8:2(Fox10:3)))
xmlport 69590 "LT XNR Imp 50"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = Item = 'urn:aa', data = 'urn:bb', Hdr = 'urn:cc';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'Item'; textelement(Cargo2)
            {
                NamespacePrefix = 'Hdr';
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Cargo2', Cargo2);
                end;
            }
            tableelement(Delta3; "LT XN1 Buf")
            {
                NamespacePrefix = 'data'; AutoSave = false;
                textattribute(Alpha4)
                {
                    NamespacePrefix = 'data';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Alpha4', Alpha4);
                    end;
                }
                fieldelement(Cargo5; Delta3.Id)
                {
                    NamespacePrefix = 'data';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('Cargo5', Format(Delta3.Id));
                    end;
                }
                tableelement(Cargo6; "LT XN1 Buf")
                {
                    NamespacePrefix = 'Hdr'; AutoSave = false;
                }
            }
            textelement(Mike7)
            {
                NamespacePrefix = 'Hdr'; textelement(Hotel8)
                {
                    NamespacePrefix = 'data'; textattribute(Delta9)
                    {
                        NamespacePrefix = 'Hdr';
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('Delta9', Delta9);
                        end;
                    }
                    textelement(Fox10)
                    {
                        NamespacePrefix = 'Hdr';
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('Fox10', Fox10);
                        end;
                    }
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Hotel8', Hotel8);
                    end;
                }
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Mike7', Mike7);
                end;
            }
            trigger OnAfterAssignVariable()
            begin
                Log.Add('Root', Root);
            end;
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// BlankChildOfNamedRoot: Root:3(Mike2:2(Kilo3:1) taCargo4:b)
xmlport 69591 "LT XNR Imp 51"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:ee', data = 'urn:dflt', xs2 = 'urn:cc', z_1 = 'urn:dflt'; DefaultNamespace = 'urn:dflt'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'z_1'; textelement(Mike2)
            {
                NamespacePrefix = 'xs2'; textelement(Kilo3)
                {
                    NamespacePrefix = 'data';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Kilo3', Kilo3);
                    end;
                }
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Mike2', Mike2);
                end;
            }
            tableelement(Cargo4; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false;
            }
            trigger OnAfterAssignVariable()
            begin
                Log.Add('Root', Root);
            end;
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// BlankChildInDeclaredUri: Root:3(taAlpha3:3(Delta5:b taIndia6:3))
xmlport 69592 "LT XNR Imp 52"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:ee', Hdr = 'urn:aa', xs2 = 'urn:bb', pq = 'urn:cc'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'pq'; textattribute(Delta2)
            {
                NamespacePrefix = 'xs2';
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Delta2', Delta2);
                end;
            }
            tableelement(Alpha3; "LT XN1 Buf")
            {
                NamespacePrefix = 'pq'; AutoSave = false;
                fieldattribute(Echo4; Alpha3.Id)
                {
                    NamespacePrefix = 'pq';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('Echo4', Format(Alpha3.Id));
                    end;
                }
                textelement(Delta5)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Delta5', Delta5);
                    end;
                }
                tableelement(India6; "LT XN1 Buf")
                {
                    NamespacePrefix = 'pq'; AutoSave = false;
                }
            }
            trigger OnAfterAssignVariable()
            begin
                Log.Add('Root', Root);
            end;
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// ChildrenCheckedBelowUnknownRoot: Root:2(Cargo2:2(Lima4:o(Mike5:1 Cargo6:o)) taEcho7:1 taGolf9:2(fiFox11:2))
xmlport 69593 "LT XNR Imp 53"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:dflt', z_1 = 'urn:aa', data = 'urn:bb'; DefaultNamespace = 'urn:dflt'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'data'; textelement(Cargo2)
            {
                NamespacePrefix = 'data'; textattribute(Bravo3)
                {
                    NamespacePrefix = 'data';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Bravo3', Bravo3);
                    end;
                }
                textelement(Lima4)
                {
                    textelement(Mike5)
                    {
                        NamespacePrefix = 'z_1';
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('Mike5', Mike5);
                        end;
                    }
                    textelement(Cargo6)
                    {
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('Cargo6', Cargo6);
                        end;
                    }
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Lima4', Lima4);
                    end;
                }
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Cargo2', Cargo2);
                end;
            }
            tableelement(Echo7; "LT XN1 Buf")
            {
                NamespacePrefix = 'z_1'; AutoSave = false;
                textattribute(Echo8)
                {
                    NamespacePrefix = 'z_1';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Echo8', Echo8);
                    end;
                }
            }
            tableelement(Golf9; "LT XN1 Buf")
            {
                NamespacePrefix = 'data'; AutoSave = false;
                fieldattribute(Delta10; Golf9.Id)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('Delta10', Format(Golf9.Id));
                    end;
                }
                fieldelement(Fox11; Golf9.Id)
                {
                    NamespacePrefix = 'data';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('Fox11', Format(Golf9.Id));
                    end;
                }
            }
            trigger OnAfterAssignVariable()
            begin
                Log.Add('Root', Root);
            end;
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// XmlnsPosition: taRoot:3(fiFox2:1)
xmlport 69594 "LT XNR Imp 54"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = data = 'urn:aa', v = 'urn:bb', Item = 'urn:cc'; DefaultNamespace = 'urn:dflt'; UseDefaultNamespace = true;
    schema
    {
        tableelement(Root; "LT XN1 Buf")
        {
            NamespacePrefix = 'Item'; AutoSave = false;
            fieldelement(Fox2; Root.Id)
            {
                NamespacePrefix = 'data';
                trigger OnAfterAssignField()
                begin
                    Log.Add('Fox2', Format(Root.Id));
                end;
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// EqualUris, RootRebound: taRoot:1(fiDelta2:2 fiLima3:1)
xmlport 69595 "LT XNR Imp 55"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = Hdr = 'urn:bb', data = 'urn:bb', pq = 'urn:bb'; UseDefaultNamespace = true;
    schema
    {
        tableelement(Root; "LT XN1 Buf")
        {
            NamespacePrefix = 'Hdr'; AutoSave = false;
            fieldelement(Delta2; Root.Id)
            {
                NamespacePrefix = 'data';
                trigger OnAfterAssignField()
                begin
                    Log.Add('Delta2', Format(Root.Id));
                end;
            }
            fieldelement(Lima3; Root.Id)
            {
                NamespacePrefix = 'Hdr';
                trigger OnAfterAssignField()
                begin
                    Log.Add('Lima3', Format(Root.Id));
                end;
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}

// SameGlobalNameTwice: taRoot:2(Root:b Bravo5:2)
xmlport 69596 "LT XNR Imp 56"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:microsoft-dynamics-nav/xmlports/x69596', Hdr = 'urn:aa', a = 'urn:bb'; UseDefaultNamespace = true;
    schema
    {
        tableelement(Root; "LT XN1 Buf")
        {
            NamespacePrefix = 'a'; AutoSave = false;
            textattribute(Cargo2)
            {
                NamespacePrefix = 'Hdr';
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Cargo2', Cargo2);
                end;
            }
            textelement(Delta3)
            {
                XmlName = 'Root'; NamespacePrefix = ''; textattribute(Mike4)
                {
                    NamespacePrefix = 'a';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Mike4', Mike4);
                    end;
                }
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Delta3', Delta3);
                end;
            }
            textelement(Bravo5)
            {
                NamespacePrefix = 'a'; textattribute(Cargo6)
                {
                    NamespacePrefix = 'Hdr';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('Cargo6', Cargo6);
                    end;
                }
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Bravo5', Bravo5);
                end;
            }
        }
    }
    var Log: Codeunit "LT XNR Log";
}
