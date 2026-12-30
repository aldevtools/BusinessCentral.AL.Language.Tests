// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Fixtures used: table LT XN1 Buf (LTXN1Buf.Table.al); read by codeunit 69522 "LT XNR Tests"
// Ports for the namespace prefix exports (aldevtools/BusinessCentral.AL.Runner#12531). The comment above a port names what it varies.
// BC versions: 27-29

// NoDefaultNs, 1Pfx, RootNs1, AllPrefixes
xmlport 69541 "LT XNR Exp 01"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// NoDefaultNs, 2Pfx, Uri12Same, RootNs1, AllPrefixes
xmlport 69542 "LT XNR Exp 02"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
        }
    }
}

// NoDefaultNs, BlankEntry, 1Pfx, RootBlank, AllPrefixes
xmlport 69543 "LT XNR Exp 03"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = '';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// NoDefaultNs, BlankEntry, 1Pfx, RootNs1, AllPrefixes
xmlport 69544 "LT XNR Exp 04"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// NoDefaultNs, BlankEntry, 1Pfx, RootNs1, Table, AllPrefixes
xmlport 69545 "LT XNR Exp 05"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        tableelement(Root; "LT XN1 Buf")
        {
            NamespacePrefix = 'ns1'; AutoSave = false;
            fieldattribute(FAo; Root.Id)
            {
            }
            fieldattribute(FAb; Root.Id)
            {
                NamespacePrefix = '';
            }
            fieldattribute(FA1; Root.Id)
            {
                NamespacePrefix = 'ns1';
            }
            fieldelement(Fo; Root.Id)
            {
            }
            fieldelement(Fb; Root.Id)
            {
                NamespacePrefix = '';
            }
            fieldelement(F1; Root.Id)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// NoDefaultNs, BlankEntry, 2Pfx, Uri12Same, RootNs2, AllPrefixes
xmlport 69546 "LT XNR Exp 06"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1', ns2 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns2';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
        }
    }
}

// DefaultNsUnused, 1Pfx, Uri1AsDefault, RootNs1, AllPrefixes
xmlport 69547 "LT XNR Exp 07"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:d'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = false;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// DefaultNsUnused, BlankEntry, 1Pfx, RootNs1, AllPrefixes
xmlport 69548 "LT XNR Exp 08"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = false;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// DefaultNsUsed, 1Pfx, RootBare, AllPrefixes
xmlport 69549 "LT XNR Exp 09"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// DefaultNsUsed, 1Pfx, RootNs1, AllPrefixes
xmlport 69550 "LT XNR Exp 10"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// DefaultNsUsed, 1Pfx, Uri1AsDefault, RootBlank, AllPrefixes
xmlport 69551 "LT XNR Exp 11"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:d'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = '';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// DefaultNsUsed, 2Pfx, Uri12Same, RootBlank, AllPrefixes
xmlport 69552 "LT XNR Exp 12"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = '';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
        }
    }
}

// DefaultNsUsed, 2Pfx, Uri12Same, RootNs1, AllPrefixes
xmlport 69553 "LT XNR Exp 13"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
        }
    }
}

// DefaultNsUsed, 2Pfx, Uri2AsDefault, RootNs1, AllPrefixes
xmlport 69554 "LT XNR Exp 14"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:d'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
        }
    }
}

// DefaultNsUsed, 3Pfx, Uri13Same, RootNs1, AllPrefixes
xmlport 69555 "LT XNR Exp 15"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:2', ns3 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textattribute(RA3)
            {
                NamespacePrefix = 'ns3';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(T3)
            {
                NamespacePrefix = 'ns3';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(GoA3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoT3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(GbA3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbT3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(G1A3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1T3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(G2A3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2T3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(G3)
            {
                NamespacePrefix = 'ns3'; textattribute(G3Ao)
                {
                }
                textattribute(G3Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G3A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G3A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(G3A3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(G3To)
                {
                }
                textelement(G3Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G3T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G3T2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G3T3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(RoA3; Ro.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoF3; Ro.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(RbA3; Rb.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbF3; Rb.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(R1A3; R1.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1F3; R1.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(R2A3; R2.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2F3; R2.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(R3; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns3'; AutoSave = false; fieldattribute(R3Ao; R3.Id)
                {
                }
                fieldattribute(R3Ab; R3.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R3A1; R3.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R3A2; R3.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(R3A3; R3.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(R3Fo; R3.Id)
                {
                }
                fieldelement(R3Fb; R3.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R3F1; R3.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R3F2; R3.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R3F3; R3.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
        }
    }
}

// DefaultNsUsed, 3Pfx, AllUrisSame, RootNs2, AllPrefixes
xmlport 69556 "LT XNR Exp 16"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1', ns3 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns2';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textattribute(RA3)
            {
                NamespacePrefix = 'ns3';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(T3)
            {
                NamespacePrefix = 'ns3';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(GoA3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoT3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(GbA3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbT3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(G1A3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1T3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(G2A3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2T3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            textelement(G3)
            {
                NamespacePrefix = 'ns3'; textattribute(G3Ao)
                {
                }
                textattribute(G3Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G3A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G3A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textattribute(G3A3)
                {
                    NamespacePrefix = 'ns3';
                }
                textelement(G3To)
                {
                }
                textelement(G3Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G3T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G3T2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G3T3)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(RoA3; Ro.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoF3; Ro.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(RbA3; Rb.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbF3; Rb.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(R1A3; R1.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1F3; R1.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(R2A3; R2.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2F3; R2.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
            tableelement(R3; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns3'; AutoSave = false; fieldattribute(R3Ao; R3.Id)
                {
                }
                fieldattribute(R3Ab; R3.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R3A1; R3.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R3A2; R3.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldattribute(R3A3; R3.Id)
                {
                    NamespacePrefix = 'ns3';
                }
                fieldelement(R3Fo; R3.Id)
                {
                }
                fieldelement(R3Fb; R3.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R3F1; R3.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R3F2; R3.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R3F3; R3.Id)
                {
                    NamespacePrefix = 'ns3';
                }
            }
        }
    }
}

// DefaultNsUsed, BlankEntry, 1Pfx, Uri1AsBlank, RootNs1, AllPrefixes
xmlport 69557 "LT XNR Exp 17"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:e'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// DefaultNsUsed, BlankEntry, 1Pfx, BlankAsDefault, RootNs1, AllPrefixes
xmlport 69558 "LT XNR Exp 18"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:d', ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// DefaultNsUsed, BlankEntry, 2Pfx, RootNs2, Table, AllPrefixes
xmlport 69559 "LT XNR Exp 19"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1', ns2 = 'urn:2'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        tableelement(Root; "LT XN1 Buf")
        {
            NamespacePrefix = 'ns2'; AutoSave = false;
            fieldattribute(FAo; Root.Id)
            {
            }
            fieldattribute(FAb; Root.Id)
            {
                NamespacePrefix = '';
            }
            fieldattribute(FA1; Root.Id)
            {
                NamespacePrefix = 'ns1';
            }
            fieldattribute(FA2; Root.Id)
            {
                NamespacePrefix = 'ns2';
            }
            fieldelement(Fo; Root.Id)
            {
            }
            fieldelement(Fb; Root.Id)
            {
                NamespacePrefix = '';
            }
            fieldelement(F1; Root.Id)
            {
                NamespacePrefix = 'ns1';
            }
            fieldelement(F2; Root.Id)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
        }
    }
}

// GeneratedNs, 1Pfx, RootNs1, AllPrefixes
xmlport 69560 "LT XNR Exp 20"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// GeneratedNs, 2Pfx, Uri12Same, RootBlank, AllPrefixes
xmlport 69561 "LT XNR Exp 21"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = '';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textattribute(RA2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(T2)
            {
                NamespacePrefix = 'ns2';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GoA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(GbA2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbT2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G1A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            textelement(G2)
            {
                NamespacePrefix = 'ns2'; textattribute(G2Ao)
                {
                }
                textattribute(G2Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G2A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textattribute(G2A2)
                {
                    NamespacePrefix = 'ns2';
                }
                textelement(G2To)
                {
                }
                textelement(G2Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G2T1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G2T2)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RoA2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoF2; Ro.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(RbA2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbF2; Rb.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R1A2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1F2; R1.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
            tableelement(R2; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns2'; AutoSave = false; fieldattribute(R2Ao; R2.Id)
                {
                }
                fieldattribute(R2Ab; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R2A1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldattribute(R2A2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
                fieldelement(R2Fo; R2.Id)
                {
                }
                fieldelement(R2Fb; R2.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R2F1; R2.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R2F2; R2.Id)
                {
                    NamespacePrefix = 'ns2';
                }
            }
        }
    }
}

// GeneratedNs, BlankEntry, 1Pfx, Uri1AsDefault, RootNs1, AllPrefixes
xmlport 69562 "LT XNR Exp 22"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:microsoft-dynamics-nav/xmlports/x69562'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RAo)
            {
            }
            textattribute(RAb)
            {
                NamespacePrefix = '';
            }
            textattribute(RA1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(To)
            {
            }
            textelement(Tb)
            {
                NamespacePrefix = '';
            }
            textelement(T1)
            {
                NamespacePrefix = 'ns1';
            }
            textelement(Go)
            {
                textattribute(GoAo)
                {
                }
                textattribute(GoAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GoA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GoTo)
                {
                }
                textelement(GoTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GoT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(Gb)
            {
                NamespacePrefix = ''; textattribute(GbAo)
                {
                }
                textattribute(GbAb)
                {
                    NamespacePrefix = '';
                }
                textattribute(GbA1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(GbTo)
                {
                }
                textelement(GbTb)
                {
                    NamespacePrefix = '';
                }
                textelement(GbT1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            textelement(G1)
            {
                NamespacePrefix = 'ns1'; textattribute(G1Ao)
                {
                }
                textattribute(G1Ab)
                {
                    NamespacePrefix = '';
                }
                textattribute(G1A1)
                {
                    NamespacePrefix = 'ns1';
                }
                textelement(G1To)
                {
                }
                textelement(G1Tb)
                {
                    NamespacePrefix = '';
                }
                textelement(G1T1)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Ro; "LT XN1 Buf")
            {
                AutoSave = false; fieldattribute(RoAo; Ro.Id)
                {
                }
                fieldattribute(RoAb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RoA1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RoFo; Ro.Id)
                {
                }
                fieldelement(RoFb; Ro.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RoF1; Ro.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(Rb; "LT XN1 Buf")
            {
                NamespacePrefix = ''; AutoSave = false; fieldattribute(RbAo; Rb.Id)
                {
                }
                fieldattribute(RbAb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(RbA1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(RbFo; Rb.Id)
                {
                }
                fieldelement(RbFb; Rb.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(RbF1; Rb.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
            tableelement(R1; "LT XN1 Buf")
            {
                NamespacePrefix = 'ns1'; AutoSave = false; fieldattribute(R1Ao; R1.Id)
                {
                }
                fieldattribute(R1Ab; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldattribute(R1A1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
                fieldelement(R1Fo; R1.Id)
                {
                }
                fieldelement(R1Fb; R1.Id)
                {
                    NamespacePrefix = '';
                }
                fieldelement(R1F1; R1.Id)
                {
                    NamespacePrefix = 'ns1';
                }
            }
        }
    }
}

// NoDefaultNs, BlankEntry, 1Pfx, RootNs1, AllPrefixes, RootOwnText
xmlport 69563 "LT XNR Exp 23"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RA)
            {
                trigger OnBeforePassVariable()
                begin
                    RA := 'a';
                end;
            }
            textelement(Ho)
            {
                textattribute(HoA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HoA := 'a';
                    end;
                }
                textelement(HoT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Ho := 'h';
                end;
            }
            textelement(Jo)
            {
                textattribute(JoA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JoA := 'a';
                    end;
                }
                textelement(JoT)
                {
                    NamespacePrefix = 'ns1';
                }
                trigger OnBeforePassVariable()
                begin
                    Jo := 'j';
                end;
            }
            textelement(Hb)
            {
                NamespacePrefix = ''; textattribute(HbA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HbA := 'a';
                    end;
                }
                textelement(HbT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Hb := 'h';
                end;
            }
            textelement(Jb)
            {
                NamespacePrefix = ''; textattribute(JbA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JbA := 'a';
                    end;
                }
                textelement(JbT)
                {
                    NamespacePrefix = 'ns1';
                }
                trigger OnBeforePassVariable()
                begin
                    Jb := 'j';
                end;
            }
            textelement(H1)
            {
                NamespacePrefix = 'ns1'; textattribute(H1A)
                {
                    trigger OnBeforePassVariable()
                    begin
                        H1A := 'a';
                    end;
                }
                textelement(H1T)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    H1 := 'h';
                end;
            }
            textelement(J1)
            {
                NamespacePrefix = 'ns1'; textattribute(J1A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        J1A := 'a';
                    end;
                }
                textelement(J1T)
                {
                    NamespacePrefix = 'ns1';
                }
                trigger OnBeforePassVariable()
                begin
                    J1 := 'j';
                end;
            }
            textelement(K)
            {
                NamespacePrefix = 'ns1'; textelement(L)
                {
                    textelement(LT)
                    {
                    }
                    trigger OnBeforePassVariable()
                    begin
                        L := 'l';
                    end;
                }
            }
            trigger OnBeforePassVariable()
            begin
                Root := 'r';
            end;
        }
    }
}

// DefaultNsUsed, 1Pfx, RootNs1, AllPrefixes
xmlport 69564 "LT XNR Exp 24"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textattribute(RA)
            {
                trigger OnBeforePassVariable()
                begin
                    RA := 'a';
                end;
            }
            textelement(Ho)
            {
                textattribute(HoA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HoA := 'a';
                    end;
                }
                textelement(HoT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Ho := 'h';
                end;
            }
            textelement(Jo)
            {
                textattribute(JoA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JoA := 'a';
                    end;
                }
                textelement(JoT)
                {
                    NamespacePrefix = 'ns1';
                }
                trigger OnBeforePassVariable()
                begin
                    Jo := 'j';
                end;
            }
            textelement(Hb)
            {
                NamespacePrefix = ''; textattribute(HbA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HbA := 'a';
                    end;
                }
                textelement(HbT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Hb := 'h';
                end;
            }
            textelement(Jb)
            {
                NamespacePrefix = ''; textattribute(JbA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JbA := 'a';
                    end;
                }
                textelement(JbT)
                {
                    NamespacePrefix = 'ns1';
                }
                trigger OnBeforePassVariable()
                begin
                    Jb := 'j';
                end;
            }
            textelement(H1)
            {
                NamespacePrefix = 'ns1'; textattribute(H1A)
                {
                    trigger OnBeforePassVariable()
                    begin
                        H1A := 'a';
                    end;
                }
                textelement(H1T)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    H1 := 'h';
                end;
            }
            textelement(J1)
            {
                NamespacePrefix = 'ns1'; textattribute(J1A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        J1A := 'a';
                    end;
                }
                textelement(J1T)
                {
                    NamespacePrefix = 'ns1';
                }
                trigger OnBeforePassVariable()
                begin
                    J1 := 'j';
                end;
            }
            textelement(K)
            {
                NamespacePrefix = 'ns1'; textelement(L)
                {
                    textelement(LT)
                    {
                    }
                    trigger OnBeforePassVariable()
                    begin
                        L := 'l';
                    end;
                }
            }
        }
    }
}

// DefaultNsUsed, 2Pfx, Uri12Same, RootBare, AllPrefixes
xmlport 69565 "LT XNR Exp 25"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:1'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        textelement(Root)
        {
            textattribute(RA)
            {
                trigger OnBeforePassVariable()
                begin
                    RA := 'a';
                end;
            }
            textelement(Ho)
            {
                textattribute(HoA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HoA := 'a';
                    end;
                }
                textelement(HoT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Ho := 'h';
                end;
            }
            textelement(Jo)
            {
                textattribute(JoA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JoA := 'a';
                    end;
                }
                textelement(JoT)
                {
                    NamespacePrefix = 'ns2';
                }
                trigger OnBeforePassVariable()
                begin
                    Jo := 'j';
                end;
            }
            textelement(Hb)
            {
                NamespacePrefix = ''; textattribute(HbA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HbA := 'a';
                    end;
                }
                textelement(HbT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Hb := 'h';
                end;
            }
            textelement(Jb)
            {
                NamespacePrefix = ''; textattribute(JbA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JbA := 'a';
                    end;
                }
                textelement(JbT)
                {
                    NamespacePrefix = 'ns2';
                }
                trigger OnBeforePassVariable()
                begin
                    Jb := 'j';
                end;
            }
            textelement(H1)
            {
                NamespacePrefix = 'ns1'; textattribute(H1A)
                {
                    trigger OnBeforePassVariable()
                    begin
                        H1A := 'a';
                    end;
                }
                textelement(H1T)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    H1 := 'h';
                end;
            }
            textelement(J1)
            {
                NamespacePrefix = 'ns1'; textattribute(J1A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        J1A := 'a';
                    end;
                }
                textelement(J1T)
                {
                    NamespacePrefix = 'ns2';
                }
                trigger OnBeforePassVariable()
                begin
                    J1 := 'j';
                end;
            }
            textelement(H2)
            {
                NamespacePrefix = 'ns2'; textattribute(H2A)
                {
                    trigger OnBeforePassVariable()
                    begin
                        H2A := 'a';
                    end;
                }
                textelement(H2T)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    H2 := 'h';
                end;
            }
            textelement(J2)
            {
                NamespacePrefix = 'ns2'; textattribute(J2A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        J2A := 'a';
                    end;
                }
                textelement(J2T)
                {
                    NamespacePrefix = 'ns2';
                }
                trigger OnBeforePassVariable()
                begin
                    J2 := 'j';
                end;
            }
            textelement(K)
            {
                NamespacePrefix = 'ns2'; textelement(L)
                {
                    textelement(LT)
                    {
                    }
                    trigger OnBeforePassVariable()
                    begin
                        L := 'l';
                    end;
                }
            }
        }
    }
}

// DefaultNsUsed, 3Pfx, RootNs3, Table, AllPrefixes
xmlport 69566 "LT XNR Exp 26"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', ns2 = 'urn:2', ns3 = 'urn:3'; DefaultNamespace = 'urn:d'; UseDefaultNamespace = true;
    schema
    {
        tableelement(Root; "LT XN1 Buf")
        {
            NamespacePrefix = 'ns3'; AutoSave = false;
            textelement(Ho)
            {
                textattribute(HoA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HoA := 'a';
                    end;
                }
                textelement(HoT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Ho := 'h';
                end;
            }
            textelement(Jo)
            {
                textattribute(JoA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JoA := 'a';
                    end;
                }
                textelement(JoT)
                {
                    NamespacePrefix = 'ns3';
                }
                trigger OnBeforePassVariable()
                begin
                    Jo := 'j';
                end;
            }
            textelement(Hb)
            {
                NamespacePrefix = ''; textattribute(HbA)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HbA := 'a';
                    end;
                }
                textelement(HbT)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    Hb := 'h';
                end;
            }
            textelement(Jb)
            {
                NamespacePrefix = ''; textattribute(JbA)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        JbA := 'a';
                    end;
                }
                textelement(JbT)
                {
                    NamespacePrefix = 'ns3';
                }
                trigger OnBeforePassVariable()
                begin
                    Jb := 'j';
                end;
            }
            textelement(H1)
            {
                NamespacePrefix = 'ns1'; textattribute(H1A)
                {
                    trigger OnBeforePassVariable()
                    begin
                        H1A := 'a';
                    end;
                }
                textelement(H1T)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    H1 := 'h';
                end;
            }
            textelement(J1)
            {
                NamespacePrefix = 'ns1'; textattribute(J1A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        J1A := 'a';
                    end;
                }
                textelement(J1T)
                {
                    NamespacePrefix = 'ns3';
                }
                trigger OnBeforePassVariable()
                begin
                    J1 := 'j';
                end;
            }
            textelement(H2)
            {
                NamespacePrefix = 'ns2'; textattribute(H2A)
                {
                    trigger OnBeforePassVariable()
                    begin
                        H2A := 'a';
                    end;
                }
                textelement(H2T)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    H2 := 'h';
                end;
            }
            textelement(J2)
            {
                NamespacePrefix = 'ns2'; textattribute(J2A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        J2A := 'a';
                    end;
                }
                textelement(J2T)
                {
                    NamespacePrefix = 'ns3';
                }
                trigger OnBeforePassVariable()
                begin
                    J2 := 'j';
                end;
            }
            textelement(H3)
            {
                NamespacePrefix = 'ns3'; textattribute(H3A)
                {
                    trigger OnBeforePassVariable()
                    begin
                        H3A := 'a';
                    end;
                }
                textelement(H3T)
                {
                }
                trigger OnBeforePassVariable()
                begin
                    H3 := 'h';
                end;
            }
            textelement(J3)
            {
                NamespacePrefix = 'ns3'; textattribute(J3A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnBeforePassVariable()
                    begin
                        J3A := 'a';
                    end;
                }
                textelement(J3T)
                {
                    NamespacePrefix = 'ns3';
                }
                trigger OnBeforePassVariable()
                begin
                    J3 := 'j';
                end;
            }
            textelement(K)
            {
                NamespacePrefix = 'ns3'; textelement(L)
                {
                    textelement(LT)
                    {
                    }
                    trigger OnBeforePassVariable()
                    begin
                        L := 'l';
                    end;
                }
            }
        }
    }
}
