// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10646 (runner pull request 11262, review round 6).
// Area: the row an XmlPort export has read ahead when the group 1 filters change in OnAfterGetRecord of its first row. The
//   value: the rows the trigger saw ("row1"), the row in OnPostXmlPort ("post") and the exported text ("out:"). Of the XML
//   lines only the printable characters (codes 33 to 126) are kept: the UTF-16 bytes read as text hold others.
//   Table "REC FG1 G1 Row" (declared in RECFG1SetChanges.Codeunit.al), rows 1 to 5: Flag = even, Tag = 6 - Id, Dec = Id,
//   Name = 'N' + Id. Every filter named below is set in filter group 1 by another variable of the table.
// Test names: format (Xml, Text) _ MaxOccurs (Once, Many) _ F (Flag = true set at the start) or A (not set) _ change in the
//   first row: Same (none), Back (Flag removed), Repl5, Repl3, Repl1 (Flag replaced by Tag = 1, 3, 5: row 5, 3, 1),
//   None (Dec = 3 added).
// BC versions: 28.5 (measured with a standalone app, two equal runs); 27.5 and 29.0 by the corpus CI

codeunit 63322 "REC FG1 RA Set"
{
    SingleInstance = true;

    var
        Seen: Text;
        Calls: Integer;

    procedure Reset()
    var
        R: Record "REC FG1 G1 Row";
        I: Integer;
    begin
        Act('clear');
        R.Reset();
        R.DeleteAll();
        for I := 1 to 5 do begin
            R.Init();
            R.Id := I;
            R.Flag := I mod 2 = 0;
            R.Tag := 6 - I;
            R.Dec := I;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
        Seen := '';
        Calls := 0;
        Commit();
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure First(): Boolean
    begin
        Calls += 1;
        exit(Calls = 1);
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Act(What: Text)
    var
        R: Record "REC FG1 G1 Row";
    begin
        R.FilterGroup(1);
        case What of
            'clear':
                begin
                    R.SetRange(Flag);
                    R.SetRange(Tag);
                    R.SetRange(Dec);
                    R.SetRange(Name);
                end;
            'flag':
                R.SetRange(Flag, true);
            'unflag':
                R.SetRange(Flag);
            'dec3':
                R.SetRange(Dec, 3);
            'dec13':
                R.SetRange(Dec, 1, 3);
            'dec35':
                R.SetRange(Dec, 3, 5);
            'undec':
                R.SetRange(Dec);
            'name3':
                R.SetRange(Name, 'N3');
            'tag1':
                R.SetRange(Tag, 1);
            'tag3':
                R.SetRange(Tag, 3);
            'tag5':
                R.SetRange(Tag, 5);
        end;
        R.FilterGroup(0);
    end;

    procedure Acts(List: Text)
    var
        Part: Text;
    begin
        foreach Part in List.Split(',') do
            if Part <> '' then
                Act(Part);
    end;
}

xmlport 63304 "REC FG1 RA Xml Once"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }
                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;

    procedure Change(List: Text)
    begin
        InRow := List;
    end;
}

xmlport 63305 "REC FG1 RA Xml Many"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                fieldelement(Id; Rows.Id) { }
                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;

    procedure Change(List: Text)
    begin
        InRow := List;
    end;
}

xmlport 63306 "REC FG1 RA Text Once"
{
    Direction = Export;
    UseRequestPage = false;
    Format = VariableText;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }
                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;

    procedure Change(List: Text)
    begin
        InRow := List;
    end;
}

xmlport 63307 "REC FG1 RA Text Many"
{
    Direction = Export;
    UseRequestPage = false;
    Format = VariableText;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                fieldelement(Id; Rows.Id) { }
                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;

    procedure Change(List: Text)
    begin
        InRow := List;
    end;
}

codeunit 63323 "REC FG1 RA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Xml_Once_F_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_F_Same', S.Result());
        Observer.Expect('Xml_Once_F_Same', 'row2 post4 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_A_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_A_Same', S.Result());
        Observer.Expect('Xml_Once_A_Same', 'row1 post2 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_F_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_F_Back', S.Result());
        Observer.Expect('Xml_Once_F_Back', 'row2 post3 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_A_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_A_Back', S.Result());
        Observer.Expect('Xml_Once_A_Back', 'row1 post2 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_F_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_F_Repl5', S.Result());
        Observer.Expect('Xml_Once_F_Repl5', 'row2 post5 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_A_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_A_Repl5', S.Result());
        Observer.Expect('Xml_Once_A_Repl5', 'row1 post5 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_F_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_F_Repl3', S.Result());
        Observer.Expect('Xml_Once_F_Repl3', 'row2 post3 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_A_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_A_Repl3', S.Result());
        Observer.Expect('Xml_Once_A_Repl3', 'row1 post3 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_F_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_F_Repl1', S.Result());
        Observer.Expect('Xml_Once_F_Repl1', 'row2 post2 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_A_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_A_Repl1', S.Result());
        Observer.Expect('Xml_Once_A_Repl1', 'row1 post1 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_F_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_F_None', S.Result());
        Observer.Expect('Xml_Once_F_None', 'row2 post2 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Once_A_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Once_A_None', S.Result());
        Observer.Expect('Xml_Once_A_None', 'row1 post3 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_F_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_F_Same', S.Result());
        Observer.Expect('Xml_Many_F_Same', 'row2 row4 post4 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows><Rows><Id>4</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_A_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_A_Same', S.Result());
        Observer.Expect('Xml_Many_A_Same', 'row1 row2 row3 row4 row5 post5 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows><Rows><Id>2</Id></Rows><Rows><Id>3</Id></Rows><Rows><Id>4</Id></Rows><Rows><Id>5</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_F_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_F_Back', S.Result());
        Observer.Expect('Xml_Many_F_Back', 'row2 row3 row4 row5 post5 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows><Rows><Id>3</Id></Rows><Rows><Id>4</Id></Rows><Rows><Id>5</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_A_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_A_Back', S.Result());
        Observer.Expect('Xml_Many_A_Back', 'row1 row2 row3 row4 row5 post5 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows><Rows><Id>2</Id></Rows><Rows><Id>3</Id></Rows><Rows><Id>4</Id></Rows><Rows><Id>5</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_F_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_F_Repl5', S.Result());
        Observer.Expect('Xml_Many_F_Repl5', 'row2 row5 post5 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows><Rows><Id>5</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_A_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_A_Repl5', S.Result());
        Observer.Expect('Xml_Many_A_Repl5', 'row1 row5 post5 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows><Rows><Id>5</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_F_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_F_Repl3', S.Result());
        Observer.Expect('Xml_Many_F_Repl3', 'row2 row3 post3 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows><Rows><Id>3</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_A_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_A_Repl3', S.Result());
        Observer.Expect('Xml_Many_A_Repl3', 'row1 row3 post3 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows><Rows><Id>3</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_F_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_F_Repl1', S.Result());
        Observer.Expect('Xml_Many_F_Repl1', 'row2 post2 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_A_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_A_Repl1', S.Result());
        Observer.Expect('Xml_Many_A_Repl1', 'row1 post1 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_F_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_F_None', S.Result());
        Observer.Expect('Xml_Many_F_None', 'row2 post2 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>2</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Many_A_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Xml Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            Xml += Printable(Line);
        end;
        S.Add(Xml);
        Observer.Observe('Xml_Many_A_None', S.Result());
        Observer.Expect('Xml_Many_A_None', 'row1 row3 post3 out: <?xmlversion="1.0"encoding="UTF-16"standalone="no"?><Root><Rows><Id>1</Id></Rows><Rows><Id>3</Id></Rows></Root> ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_F_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_F_Same', S.Result());
        Observer.Expect('Text_Once_F_Same', 'row2 post4 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_A_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_A_Same', S.Result());
        Observer.Expect('Text_Once_A_Same', 'row1 post2 out: "1" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_F_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_F_Back', S.Result());
        Observer.Expect('Text_Once_F_Back', 'row2 post3 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_A_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_A_Back', S.Result());
        Observer.Expect('Text_Once_A_Back', 'row1 post2 out: "1" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_F_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_F_Repl5', S.Result());
        Observer.Expect('Text_Once_F_Repl5', 'row2 post5 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_A_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_A_Repl5', S.Result());
        Observer.Expect('Text_Once_A_Repl5', 'row1 post5 out: "1" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_F_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_F_Repl3', S.Result());
        Observer.Expect('Text_Once_F_Repl3', 'row2 post3 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_A_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_A_Repl3', S.Result());
        Observer.Expect('Text_Once_A_Repl3', 'row1 post3 out: "1" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_F_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_F_Repl1', S.Result());
        Observer.Expect('Text_Once_F_Repl1', 'row2 post2 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_A_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_A_Repl1', S.Result());
        Observer.Expect('Text_Once_A_Repl1', 'row1 post1 out: "1" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_F_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_F_None', S.Result());
        Observer.Expect('Text_Once_F_None', 'row2 post2 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Once_A_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Once_A_None', S.Result());
        Observer.Expect('Text_Once_A_None', 'row1 post3 out: "1" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_F_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_F_Same', S.Result());
        Observer.Expect('Text_Many_F_Same', 'row2 row4 post4 out: "2" "4" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_A_Same()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_A_Same', S.Result());
        Observer.Expect('Text_Many_A_Same', 'row1 row2 row3 row4 row5 post5 out: "1" "2" "3" "4" "5" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_F_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_F_Back', S.Result());
        Observer.Expect('Text_Many_F_Back', 'row2 row3 row4 row5 post5 out: "2" "3" "4" "5" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_A_Back()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_A_Back', S.Result());
        Observer.Expect('Text_Many_A_Back', 'row1 row2 row3 row4 row5 post5 out: "1" "2" "3" "4" "5" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_F_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_F_Repl5', S.Result());
        Observer.Expect('Text_Many_F_Repl5', 'row2 row5 post5 out: "2" "5" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_A_Repl5()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag1,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_A_Repl5', S.Result());
        Observer.Expect('Text_Many_A_Repl5', 'row1 row5 post5 out: "1" "5" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_F_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_F_Repl3', S.Result());
        Observer.Expect('Text_Many_F_Repl3', 'row2 row3 post3 out: "2" "3" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_A_Repl3()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag3,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_A_Repl3', S.Result());
        Observer.Expect('Text_Many_A_Repl3', 'row1 row3 post3 out: "1" "3" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_F_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_F_Repl1', S.Result());
        Observer.Expect('Text_Many_F_Repl1', 'row2 post2 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_A_Repl1()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('tag5,unflag');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_A_Repl1', S.Result());
        Observer.Expect('Text_Many_A_Repl1', 'row1 post1 out: "1" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_F_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_F_None', S.Result());
        Observer.Expect('Text_Many_F_None', 'row2 post2 out: "2" ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Many_A_None()
    var
        S: Codeunit "REC FG1 RA Set";
        V: XmlPort "REC FG1 RA Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Is: InStream;
        Line: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('');
        Blob.Data.CreateOutStream(Os);
        V.Change('dec3');
        V.SetDestination(Os);
        V.Export();
        Blob.Data.CreateInStream(Is);
        S.Add('out:');
        while not Is.EOS() do begin
            Is.ReadText(Line);
            S.Add(DelChr(Line, '<>', ' '));
        end;
        Observer.Observe('Text_Many_A_None', S.Result());
        Observer.Expect('Text_Many_A_None', 'row1 row3 post3 out: "1" "3" ');
        Observer.Verify();
    end;

    local procedure Printable(Line: Text) Kept: Text
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Line) do
            if (Line[I] > 32) and (Line[I] < 127) then
                Kept += CopyStr(Line, I, 1);
    end;
}
