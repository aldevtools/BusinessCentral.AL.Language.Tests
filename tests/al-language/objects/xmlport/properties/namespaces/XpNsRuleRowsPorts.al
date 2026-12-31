// Fixtures of XpNsRuleRowsTests.al (codeunit 69698 "LT XNRR Tests"): import ports whose elements repeat (aldevtools/BusinessCentral.AL.Runner#12531).
table 69696 "LT XNRR Buf"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Text[30]) { }
        field(3; B; Text[30]) { }
    }
}

table 69697 "LT XNRR Sub"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Text[30]) { }
    }
}

// local object: what the triggers of the import ports received
codeunit 69697 "LT XNRR Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;

    procedure Add(Name: Text; Value: Text)
    begin
        All.Append(Name + '=' + Value + ';');
    end;

    procedure Take() Result: Text
    begin
        Result := All.ToText();
        All.Clear();
    end;
}

// Table element in the '' namespace, a text element follows it
xmlport 69661 "LT XNRR Blank"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e';
    schema
    {
        textelement(Root)
        {
            tableelement(R; "LT XNRR Buf")
            {
                NamespacePrefix = '';
                fieldelement(RId; R.Id)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RId', Format(R.Id));
                    end;
                }
                fieldelement(RA; R.A)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RA', R.A);
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('initR', '');
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('insR', Format(R.Id) + ',' + R.A + ',' + R.B);
                end;
            }
            textelement(Tail)
            {
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Tail', Tail);
                end;
            }
        }
    }
    var Log: Codeunit "LT XNRR Log";
}

// The table element has a named prefix, the element after it none
xmlport 69662 "LT XNRR Named"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            tableelement(R; "LT XNRR Buf")
            {
                NamespacePrefix = 'ns1';
                fieldelement(RId; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RId', Format(R.Id));
                    end;
                }
                fieldelement(RA; R.A)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RA', R.A);
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('initR', '');
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('insR', Format(R.Id) + ',' + R.A + ',' + R.B);
                end;
            }
            textelement(Tail)
            {
                NamespacePrefix = '';
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Tail', Tail);
                end;
            }
        }
    }
    var Log: Codeunit "LT XNRR Log";
}

// No element follows the table element
xmlport 69663 "LT XNRR NoTail"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e';
    schema
    {
        textelement(Root)
        {
            tableelement(R; "LT XNRR Buf")
            {
                NamespacePrefix = '';
                fieldelement(RId; R.Id)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RId', Format(R.Id));
                    end;
                }
                fieldelement(RA; R.A)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RA', R.A);
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('initR', '');
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('insR', Format(R.Id) + ',' + R.A + ',' + R.B);
                end;
            }
        }
    }
    var Log: Codeunit "LT XNRR Log";
}

// A repeated text element
xmlport 69664 "LT XNRR Text"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e';
    schema
    {
        textelement(Root)
        {
            textelement(W)
            {
                NamespacePrefix = '';
                textelement(WId)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('WId', WId);
                    end;
                }
                textelement(WA)
                {
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('WA', WA);
                    end;
                }
            }
            textelement(Tail)
            {
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Tail', Tail);
                end;
            }
        }
    }
    var Log: Codeunit "LT XNRR Log";
}

// A table element inside a table element
xmlport 69665 "LT XNRR Nested"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:e', ns1 = 'urn:1';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            tableelement(R; "LT XNRR Buf")
            {
                NamespacePrefix = 'ns1';
                fieldelement(RId; R.Id)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RId', Format(R.Id));
                    end;
                }
                tableelement(S; "LT XNRR Sub")
                {
                    NamespacePrefix = '';
                    fieldelement(SId; S.Id)
                    {
                        NamespacePrefix = '';
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('SId', Format(S.Id));
                        end;
                    }
                    fieldelement(SA; S.A)
                    {
                        NamespacePrefix = '';
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('SA', S.A);
                        end;
                    }
                    trigger OnAfterInitRecord()
                    begin
                        Log.Add('initS', '');
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        Log.Add('insS', Format(S.Id) + ',' + S.A + ',');
                    end;
                }
                fieldelement(RB; R.B)
                {
                    NamespacePrefix = 'ns1';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RB', R.B);
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('initR', '');
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('insR', Format(R.Id) + ',' + R.A + ',' + R.B);
                end;
            }
            textelement(Tail)
            {
                NamespacePrefix = 'ns1';
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Tail', Tail);
                end;
            }
        }
    }
    var Log: Codeunit "LT XNRR Log";
}

// The '' entry stands after a named entry
xmlport 69666 "LT XNRR Late"
{
    Format = Xml; Direction = Both; Encoding = UTF8; UseRequestPage = false;
    Namespaces = ns1 = 'urn:1', "" = 'urn:e';
    schema
    {
        textelement(Root)
        {
            tableelement(R; "LT XNRR Buf")
            {
                NamespacePrefix = '';
                fieldelement(RId; R.Id)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RId', Format(R.Id));
                    end;
                }
                fieldelement(RA; R.A)
                {
                    NamespacePrefix = '';
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('RA', R.A);
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('initR', '');
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('insR', Format(R.Id) + ',' + R.A + ',' + R.B);
                end;
            }
            textelement(Tail)
            {
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('Tail', Tail);
                end;
            }
        }
    }
    var Log: Codeunit "LT XNRR Log";
}
