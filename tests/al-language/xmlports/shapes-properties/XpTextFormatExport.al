// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetableview-property
// Scope: in-scope
// Fixtures used: XTW Helper (XpExportShapeHelper.al)
// Probe: the export of VariableText and FixedText ports: SourceTableView together with SetTableView, text columns,
//   Width, table elements without child elements and temporary table elements. Each expected text is the Base64 of
//   the exported bytes.
// The tests XTW_Fix* are the FixedText shapes of al-runner issue 12216 (the reporter's report text), the tests
//   XTW_View* the five SetTableView states of al-runner issue 10926 (the reporter's comment of 2026-12-27 09:45) and
//   the tests XTW_Empty* the four rows of the same issue's comment of 2026-12-27 18:48. The reporter measured the same
//   bytes on BC 27.5 and 29.2.
// BC versions: 27, 28, 29

table 96600 "XTW Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByName; Name) { }
    }
}

table 96601 "XTW Src"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 96602 "XTW Pkg"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Doc; Code[10]) { }
        field(2; PkgNo; Integer) { }
        field(3; Descr; Text[30]) { }
    }
    keys
    {
        key(PK; Doc, PkgNo) { }
        key(ByDescr; Descr) { }
    }
}

// Issue 12216: AutoSave = false and a text column with Width.
xmlport 96610 "XTW Fix NoSave W8"
{
    Direction = Export;
    Format = FixedText;
    TableSeparator = '<NewLine>';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; Integer)
            {
                AutoReplace = false;
                AutoSave = false;
                AutoUpdate = false;
                UseTemporary = true;

                textelement(Label1)
                {
                    Width = 8;

                    trigger OnBeforePassVariable()
                    begin
                        Label1 := 'header';
                    end;
                }

                trigger OnPreXmlItem()
                begin
                    Row.Number := 1;
                    Row.Insert();
                end;
            }
        }
    }
}

// Issue 12216: the same with AutoSave not set.
xmlport 96611 "XTW Fix Save W8"
{
    Direction = Export;
    Format = FixedText;
    TableSeparator = '<NewLine>';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; Integer)
            {
                AutoReplace = false;
                AutoUpdate = false;
                UseTemporary = true;

                textelement(Label1)
                {
                    Width = 8;

                    trigger OnBeforePassVariable()
                    begin
                        Label1 := 'header';
                    end;
                }

                trigger OnPreXmlItem()
                begin
                    Row.Number := 1;
                    Row.Insert();
                end;
            }
        }
    }
}

// Issue 12216: two temporary rows, two text columns without Width, AutoSave = false.
xmlport 96612 "XTW Fix NoSave NoW"
{
    Direction = Export;
    Format = FixedText;
    TableSeparator = '<NewLine>';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; Integer)
            {
                AutoReplace = false;
                AutoSave = false;
                AutoUpdate = false;
                UseTemporary = true;

                textelement(Label1)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Label1 := 'header';
                    end;
                }
                textelement(Label2)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Label2 := 'x';
                    end;
                }

                trigger OnPreXmlItem()
                begin
                    Row.Number := 1;
                    Row.Insert();
                    Row.Number := 2;
                    Row.Insert();
                end;
            }
        }
    }
}

// Issue 12216: the same with AutoSave not set.
xmlport 96613 "XTW Fix Save NoW"
{
    Direction = Export;
    Format = FixedText;
    TableSeparator = '<NewLine>';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; Integer)
            {
                AutoReplace = false;
                AutoUpdate = false;
                UseTemporary = true;

                textelement(Label1)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Label1 := 'header';
                    end;
                }
                textelement(Label2)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Label2 := 'x';
                    end;
                }

                trigger OnPreXmlItem()
                begin
                    Row.Number := 1;
                    Row.Insert();
                    Row.Number := 2;
                    Row.Insert();
                end;
            }
        }
    }
}

// Issue 10926, comment of 09:45: SourceTableView = sorting("No.") only.
xmlport 96615 "XTW View Port"
{
    Direction = Export;
    Format = VariableText;
    FieldSeparator = ';';
    FieldDelimiter = '<None>';
    TextEncoding = WINDOWS;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XTW Row")
            {
                RequestFilterFields = "No.";
                SourceTableView = sorting("No.");

                textelement(Col01) { }
                textelement(Col02) { }

                trigger OnAfterGetRecord()
                begin
                    if Row.Name = 'skip' then
                        currXMLport.Skip();
                    Col01 := Row."No.";
                    Col02 := Row.Name;
                end;
            }
        }
    }
}

// Issue 10926, comment of 18:48: the first table element has no child elements.
xmlport 96616 "XTW Empty ByPk"
{
    Direction = Export;
    Format = VariableText;
    FieldSeparator = '|';
    FieldDelimiter = '<None>';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Src; "XTW Src")
            {
                MinOccurs = Zero;

                trigger OnPreXmlItem()
                begin
                    InsertPkg('B', 2, 'x');
                    InsertPkg('A', 2, 'z');
                    InsertPkg('A', 1, 'y');
                end;

                trigger OnAfterGetRecord()
                begin
                    currXMLport.Break();
                end;
            }
            tableelement(Pkg; "XTW Pkg")
            {
                SourceTableView = sorting(Doc, PkgNo);
                UseTemporary = true;
                textelement(DocNo)
                {
                    trigger OnBeforePassVariable() begin DocNo := Pkg.Doc; end;
                }
                textelement(No)
                {
                    trigger OnBeforePassVariable() begin No := Format(Pkg.PkgNo); end;
                }
                textelement(Description)
                {
                    trigger OnBeforePassVariable() begin Description := Pkg.Descr; end;
                }
            }
        }
    }

    local procedure InsertPkg(DocCode: Code[10]; PkgNumber: Integer; Text: Text[30])
    begin
        Pkg.Init();
        Pkg.Doc := DocCode;
        Pkg.PkgNo := PkgNumber;
        Pkg.Descr := Text;
        Pkg.Insert();
    end;
}

xmlport 96617 "XTW Empty ByDescr"
{
    Direction = Export;
    Format = VariableText;
    FieldSeparator = '|';
    FieldDelimiter = '<None>';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Src; "XTW Src")
            {
                MinOccurs = Zero;

                trigger OnPreXmlItem()
                begin
                    InsertPkg('B', 2, 'x');
                    InsertPkg('A', 2, 'z');
                    InsertPkg('A', 1, 'y');
                end;

                trigger OnAfterGetRecord()
                begin
                    currXMLport.Break();
                end;
            }
            tableelement(Pkg; "XTW Pkg")
            {
                SourceTableView = sorting(Descr);
                UseTemporary = true;
                textelement(DocNo)
                {
                    trigger OnBeforePassVariable() begin DocNo := Pkg.Doc; end;
                }
                textelement(No)
                {
                    trigger OnBeforePassVariable() begin No := Format(Pkg.PkgNo); end;
                }
                textelement(Description)
                {
                    trigger OnBeforePassVariable() begin Description := Pkg.Descr; end;
                }
            }
        }
    }

    local procedure InsertPkg(DocCode: Code[10]; PkgNumber: Integer; Text: Text[30])
    begin
        Pkg.Init();
        Pkg.Doc := DocCode;
        Pkg.PkgNo := PkgNumber;
        Pkg.Descr := Text;
        Pkg.Insert();
    end;
}

xmlport 96618 "XTW Empty NoView"
{
    Direction = Export;
    Format = VariableText;
    FieldSeparator = '|';
    FieldDelimiter = '<None>';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Src; "XTW Src")
            {
                MinOccurs = Zero;

                trigger OnPreXmlItem()
                begin
                    InsertPkg('B', 2, 'x');
                    InsertPkg('A', 2, 'z');
                    InsertPkg('A', 1, 'y');
                end;

                trigger OnAfterGetRecord()
                begin
                    currXMLport.Break();
                end;
            }
            tableelement(Pkg; "XTW Pkg")
            {
                UseTemporary = true;
                textelement(DocNo)
                {
                    trigger OnBeforePassVariable() begin DocNo := Pkg.Doc; end;
                }
                textelement(No)
                {
                    trigger OnBeforePassVariable() begin No := Format(Pkg.PkgNo); end;
                }
                textelement(Description)
                {
                    trigger OnBeforePassVariable() begin Description := Pkg.Descr; end;
                }
            }
        }
    }

    local procedure InsertPkg(DocCode: Code[10]; PkgNumber: Integer; Text: Text[30])
    begin
        Pkg.Init();
        Pkg.Doc := DocCode;
        Pkg.PkgNo := PkgNumber;
        Pkg.Descr := Text;
        Pkg.Insert();
    end;
}

codeunit 96699 "XTW Text Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "XTW Helper";

    [Test]
    procedure XTW_FixNoSaveWidth_Export()
    begin
        Helper.Check(Helper.Export(96610), '77u/aGVhZGVyICA=');
    end;

    [Test]
    procedure XTW_FixSaveWidth_Export()
    begin
        Helper.Check(Helper.Export(96611), '77u/aGVhZGVyICA=');
    end;

    [Test]
    procedure XTW_FixNoWidth_Export()
    begin
        Helper.Check(Helper.Export(96612), '77u/DQo=');
        Helper.Check(Helper.Export(96613), '77u/DQo=');
    end;

    [Test]
    procedure XTW_ViewNoTableView_Export()
    var
        Row: Record "XTW Row";
    begin
        SeedViewRows();
        Helper.Check(ViewExport(Row, false), 'SDE7SDINCkE7Q2hhcmxpZSDE3w0KQjtCcmF2bw0KQztBbHBoYQ==');
    end;

    [Test]
    procedure XTW_ViewTableViewFilter_Export()
    var
        Row: Record "XTW Row";
    begin
        SeedViewRows();
        Row.SetFilter("No.", '%1|%2', 'A', 'C');
        Helper.Check(ViewExport(Row, true), 'SDE7SDINCkE7Q2hhcmxpZSDE3w0KQztBbHBoYQ==');
    end;

    [Test]
    procedure XTW_ViewTableViewOtherSorting_Export()
    var
        Row: Record "XTW Row";
    begin
        SeedViewRows();
        Row.SetCurrentKey(Name);
        Helper.Check(ViewExport(Row, true), 'SDE7SDINCkE7Q2hhcmxpZSDE3w0KQjtCcmF2bw0KQztBbHBoYQ==');
    end;

    [Test]
    procedure XTW_ViewTableViewDescending_Export()
    var
        Row: Record "XTW Row";
    begin
        SeedViewRows();
        Row.Ascending(false);
        Helper.Check(ViewExport(Row, true), 'SDE7SDINCkE7Q2hhcmxpZSDE3w0KQjtCcmF2bw0KQztBbHBoYQ==');
    end;

    [Test]
    procedure XTW_ViewNoRecordInFilter_Export()
    var
        Row: Record "XTW Row";
    begin
        SeedViewRows();
        Row.SetRange("No.", 'ZZZ');
        Helper.Check(ViewExport(Row, true), 'SDE7SDINCg==');
    end;

    [Test]
    procedure XTW_EmptyFirstViewByPk_Export()
    begin
        SeedSrc(true);
        Helper.Check(Helper.Export(96616), '77u/QXwxfHkNCkF8Mnx6DQpCfDJ8eA==');
    end;

    [Test]
    procedure XTW_EmptyFirstViewByDescr_Export()
    begin
        SeedSrc(true);
        Helper.Check(Helper.Export(96617), '77u/QnwyfHgNCkF8MXx5DQpBfDJ8eg==');
    end;

    [Test]
    procedure XTW_EmptyFirstNoView_Export()
    begin
        SeedSrc(true);
        Helper.Check(Helper.Export(96618), '77u/QXwxfHkNCkF8Mnx6DQpCfDJ8eA==');
    end;

    [Test]
    procedure XTW_EmptyFirstNoSrcRow_Export()
    begin
        SeedSrc(false);
        Helper.Check(Helper.Export(96616), '77u/DQoNCkF8MXx5DQpBfDJ8eg0KQnwyfHg=');
    end;

    local procedure SeedViewRows()
    var
        Row: Record "XTW Row";
    begin
        Row.DeleteAll();
        AddRow('C', 'Alpha', 0);
        AddRow('A', 'Charlie Äß', 0);
        AddRow('D', 'skip', 0);
        AddRow('B', 'Bravo', 0);
        Commit();
    end;

    local procedure AddRow(No: Code[10]; Name: Text[30]; Grp: Integer)
    var
        Row: Record "XTW Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := Name;
        Row.Grp := Grp;
        Row.Insert();
    end;

    local procedure SeedSrc(OneRow: Boolean)
    var
        Src: Record "XTW Src";
    begin
        Src.DeleteAll();
        if OneRow then begin
            Src."No." := 'S';
            Src.Insert();
        end;
        Commit();
    end;

    // The reporter's harness: a header line in the same stream before the export.
    local procedure ViewExport(var Row: Record "XTW Row"; UseView: Boolean): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XTW View Port";
        OutStr: OutStream;
        Ok: Boolean;
    begin
        ClearLastError();
        TempBlob.CreateOutStream(OutStr, TextEncoding::Windows);
        if UseView then
            Port.SetTableView(Row);
        OutStr.WriteText('H1;H2');
        OutStr.WriteText();
        Port.SetDestination(OutStr);
        Ok := Port.Export();
        exit(Helper.Result(Ok, TempBlob));
    end;
}
