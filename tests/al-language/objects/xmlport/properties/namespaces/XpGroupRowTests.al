// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Facts: XmlPort export of a text element without a trigger (Them) in the row of a table element, holding a table element
// and a text element with its own OnBeforePassVariable, and what Skip, Break and Quit in these triggers do.
// Lines are shown as |, without indentation and without the XML declaration.
// BC versions: 27-29

// Mode picks what one trigger does: 0 NoValue skips and Note skips row 2; 1 NoValue breaks and 2 quits on row 1; 3 Note
// breaks and 4 quits on row 1; 5 row 1 of Line skips; 6 row 1 of Entry skips; 7 row 1 of Entry breaks; 8 NoValue is written.
xmlport 66901 "LT NZ Group Full"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Line; "LT NZ Row")
            {
                textelement(Them)
                {
                    textelement(Ref)
                    {
                        trigger OnBeforePassVariable()
                        begin
                            Ref := Format(Line.Id);
                            Seen += '[Ref ' + Format(Line.Id) + ']';
                        end;
                    }
                    textelement(NoValue)
                    {
                        trigger OnBeforePassVariable()
                        begin
                            Seen += '[NoValue ' + Format(Line.Id) + ']';
                            NoValue := 'nv';
                            case Mode of
                                0:
                                    currXMLport.Skip();
                                1:
                                    if Line.Id = 1 then
                                        currXMLport.Break();
                                2:
                                    if Line.Id = 1 then
                                        currXMLport.Quit();
                            end;
                        end;
                    }
                    tableelement(Entry; "LT NZ Sub")
                    {
                        MinOccurs = Zero;
                        textelement(EntryNo)
                        {
                            trigger OnBeforePassVariable()
                            begin
                                EntryNo := Format(Entry.No);
                            end;
                        }

                        trigger OnPreXmlItem()
                        begin
                            Entry.SetRange(Id, Line.Id);
                            Seen += '[PreEntry ' + Format(Line.Id) + ']';
                        end;

                        trigger OnAfterGetRecord()
                        begin
                            Seen += '[Entry ' + Format(Entry.No) + ']';
                            if (Mode = 6) and (Entry.No = 1) then
                                currXMLport.Skip();
                            if (Mode = 7) and (Entry.No = 1) then
                                currXMLport.Break();
                        end;
                    }
                    textelement(Note)
                    {
                        MinOccurs = Zero;
                        textelement(NoteText)
                        {
                            trigger OnBeforePassVariable()
                            begin
                                NoteText := 'n';
                            end;
                        }

                        trigger OnBeforePassVariable()
                        begin
                            Seen += '[Note ' + Format(Line.Id) + ']';
                            if (Mode in [0, 8]) and (Line.Id = 2) then
                                currXMLport.Skip();
                            if (Mode = 3) and (Line.Id = 1) then
                                currXMLport.Break();
                            if (Mode = 4) and (Line.Id = 1) then
                                currXMLport.Quit();
                        end;
                    }
                }

                trigger OnAfterGetRecord()
                begin
                    if (Mode = 5) and (Line.Id = 1) then
                        currXMLport.Skip();
                end;
            }
        }
    }

    var
        Mode: Integer;
        Seen: Text;

    procedure SetMode(NewMode: Integer)
    begin
        Mode := NewMode;
    end;

    procedure Got(): Text
    begin
        exit(Seen);
    end;
}

// No leaf that skips.
xmlport 66898 "LT NZ Group NoSkipLeaf"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Line; "LT NZ Row")
            {
                textelement(Them)
                {
                    textelement(Ref) { trigger OnBeforePassVariable() begin Ref := Format(Line.Id); end; }
                    tableelement(Entry; "LT NZ Sub")
                    {
                        MinOccurs = Zero;
                        textelement(EntryNo) { trigger OnBeforePassVariable() begin EntryNo := Format(Entry.No); end; }
                        trigger OnPreXmlItem() begin Entry.SetRange(Id, Line.Id); end;
                    }
                    textelement(Note)
                    {
                        MinOccurs = Zero;
                        textelement(NoteText) { trigger OnBeforePassVariable() begin NoteText := 'n'; end; }
                        trigger OnBeforePassVariable() begin if Line.Id = 2 then currXMLport.Skip(); end;
                    }
                }
            }
        }
    }
}

// A leaf that skips, a table element, no container with a trigger.
xmlport 66899 "LT NZ Group NoNote"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Line; "LT NZ Row")
            {
                textelement(Them)
                {
                    textelement(Ref) { trigger OnBeforePassVariable() begin Ref := Format(Line.Id); end; }
                    textelement(NoValue) { trigger OnBeforePassVariable() begin currXMLport.Skip(); end; }
                    tableelement(Entry; "LT NZ Sub")
                    {
                        MinOccurs = Zero;
                        textelement(EntryNo) { trigger OnBeforePassVariable() begin EntryNo := Format(Entry.No); end; }
                        trigger OnPreXmlItem() begin Entry.SetRange(Id, Line.Id); end;
                    }
                }
            }
        }
    }
}

// The grouping element has its own trigger and skips row 1.
xmlport 66900 "LT NZ Group Them Skip"
{
    Direction = Export; Format = Xml; Encoding = UTF8; UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Line; "LT NZ Row")
            {
                textelement(Them)
                {
                    textelement(Ref) { trigger OnBeforePassVariable() begin Ref := Format(Line.Id); end; }
                    textelement(NoValue) { trigger OnBeforePassVariable() begin currXMLport.Skip(); end; }
                    tableelement(Entry; "LT NZ Sub")
                    {
                        MinOccurs = Zero;
                        textelement(EntryNo) { trigger OnBeforePassVariable() begin EntryNo := Format(Entry.No); end; }
                        trigger OnPreXmlItem() begin Entry.SetRange(Id, Line.Id); end;
                    }
                    textelement(Note)
                    {
                        MinOccurs = Zero;
                        textelement(NoteText) { trigger OnBeforePassVariable() begin NoteText := 'n'; end; }
                        trigger OnBeforePassVariable() begin end;
                    }

                    trigger OnBeforePassVariable() begin if Line.Id = 1 then currXMLport.Skip(); end;
                }
                textelement(After) { trigger OnBeforePassVariable() begin After := 'a'; end; }
            }
        }
    }
}

codeunit 66880 "LT NZ Group Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Buffer: Record "LT NZ Buf" temporary;
        Assert: Codeunit Assert;

    local procedure Setup()
    var
        Row: Record "LT NZ Row";
        Sub: Record "LT NZ Sub";
    begin
        Row.DeleteAll();
        Sub.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Sub.Id := 1;
        Sub.No := 1;
        Sub.Insert();
        Sub.No := 2;
        Sub.Insert();
    end;

    local procedure Read(): Text
    var
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        Buffer.Body.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            if CopyStr(Line, 1, 5) <> '<?xml' then
                Result += DelChr(Line, '<', ' ') + '|';
        end;
        exit(Result);
    end;

    local procedure Check(XmlPortId: Integer; Expected: Text)
    var
        OutS: OutStream;
    begin
        Setup();
        Clear(Buffer);
        Buffer.Body.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        Assert.AreEqual(Expected, Read(), 'exported document');
    end;

    local procedure Run(Mode: Integer; var Port: XmlPort "LT NZ Group Full")
    var
        OutS: OutStream;
    begin
        Setup();
        Clear(Buffer);
        Buffer.Body.CreateOutStream(OutS);
        Port.SetMode(Mode);
        Port.SetDestination(OutS);
        Port.Export();
    end;

    local procedure Full(Mode: Integer; Expected: Text)
    var
        Port: XmlPort "LT NZ Group Full";
    begin
        Run(Mode, Port);
        Assert.AreEqual(Expected, Read(), 'exported document');
    end;

    [Test]
    procedure TableElementAndContainerWithTrigger()
    begin
        Check(66898, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<Entry>|<EntryNo>1</EntryNo>|</Entry>|<Entry>|<EntryNo>2</EntryNo>|</Entry>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure SkippingLeafAndTableElement()
    begin
        Check(66899, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<Entry>|<EntryNo>1</EntryNo>|</Entry>|<Entry>|<EntryNo>2</EntryNo>|</Entry>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure SkipInGroupingElement()
    begin
        Check(66900, '<Root>|<Line>|<After>a</After>|</Line>|<Line>|<Them>|<Ref>2</Ref>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|<After>a</After>|</Line>|</Root>|');
    end;

    [Test]
    procedure SkippingLeafTableElementAndContainer()
    begin
        Full(0, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<Entry>|<EntryNo>1</EntryNo>|</Entry>|<Entry>|<EntryNo>2</EntryNo>|</Entry>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure TriggerOrderInTheRow()
    var
        Port: XmlPort "LT NZ Group Full";
    begin
        Run(0, Port);
        Assert.AreEqual('[Ref 1][NoValue 1][PreEntry 1][Entry 1][Entry 2][Note 1][Ref 2][NoValue 2][PreEntry 2][Note 2]', Port.Got(), 'triggers');
    end;

    [Test]
    procedure LeafWritten()
    begin
        Full(8, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<NoValue>nv</NoValue>|<Entry>|<EntryNo>1</EntryNo>|</Entry>|<Entry>|<EntryNo>2</EntryNo>|</Entry>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|<NoValue>nv</NoValue>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure BreakInLeaf()
    begin
        Full(1, '<Root>|<Line>|<Them>|<Ref>1</Ref>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|<NoValue>nv</NoValue>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure QuitInLeaf()
    begin
        Full(2, '<Root>|<Line>|<Them>|<Ref>1</Ref>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure BreakInContainer()
    begin
        Full(3, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<NoValue>nv</NoValue>|<Entry>|<EntryNo>1</EntryNo>|</Entry>|<Entry>|<EntryNo>2</EntryNo>|</Entry>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|<NoValue>nv</NoValue>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure QuitInContainer()
    begin
        Full(4, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<NoValue>nv</NoValue>|<Entry>|<EntryNo>1</EntryNo>|</Entry>|<Entry>|<EntryNo>2</EntryNo>|</Entry>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure SkipInRowOfTableElement()
    begin
        Full(5, '<Root>|<Line>|<Them>|<Ref>2</Ref>|<NoValue>nv</NoValue>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure SkipInRowOfInnerTableElement()
    begin
        Full(6, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<NoValue>nv</NoValue>|<Entry>|<EntryNo>2</EntryNo>|</Entry>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|<NoValue>nv</NoValue>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|</Root>|');
    end;

    [Test]
    procedure BreakInRowOfInnerTableElement()
    begin
        Full(7, '<Root>|<Line>|<Them>|<Ref>1</Ref>|<NoValue>nv</NoValue>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|<Line>|<Them>|<Ref>2</Ref>|<NoValue>nv</NoValue>|<Note>|<NoteText>n</NoteText>|</Note>|</Them>|</Line>|</Root>|');
    end;
}
