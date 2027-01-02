// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); enums 69864-69871, enum 69872 (support app), enumextensions 69864, 69866, 69867, reports 69864-69866, test codeunit 69864
// Probe: al-runner issue 12433. A text of spaces typed into an Enum control on a request page, bound to a variable of the report,
// where one member has the caption ' '. Measured on BC 27.5, 28.5 and 29.0 with the same values.
// Result: one, two and ten spaces select the blank member: the control shows ' ', OnValidate runs and the report reads the
//   member's ordinal. The member may have a blank or another name, stand first or later in the declaration, have ordinal 0, 1, 2
//   or 1000, belong to an extensible or a closed enum, or be added by an enumextension of the same or another app. The same
//   through Report.Run, RunModal on a report variable, Report.RunRequestPage and on the request page of a report with a dataset.
//   Two spaces are measured on the first report's controls only.
// Not asserted here: a text in a Variant, the empty text, a control over a variable of the requestpage section, over a record
//   field or an array element, a control of a report extension, an XmlPort request page.
// BC versions: 27, 28, 29

// local object: the blank member is first and the enum is extensible, as on the reported report
enum 69864 "LT RqBlank Ext"
{
    Extensible = true;

    value(0; " ") { Caption = ' '; }
    value(1; First) { Caption = 'First'; }
    value(2; Second) { Caption = 'Second'; }
}

// local object: an extension that adds a member to the enum above
enumextension 69864 "LT RqBlank More" extends "LT RqBlank Ext"
{
    value(69864; Third) { Caption = 'Third'; }
}

// local object: the blank member is not the first one
enum 69865 "LT RqBlank Mid"
{
    Extensible = true;

    value(0; First) { Caption = 'First'; }
    value(1; " ") { Caption = ' '; }
    value(2; Second) { Caption = 'Second'; }
}

// local object: request page controls over variables
report 69864 "LT RqBlank Report"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Outer)
                {
                    Caption = 'Outer';

                    group(Inner)
                    {
                        Caption = 'Inner';

                        field(Plain; PlainVar)
                        {
                            ApplicationArea = All;
                            Caption = 'Plain choice';
                            ToolTip = 'Specifies a choice.';
                        }
                        field(Checked; CheckedVar)
                        {
                            ApplicationArea = All;

                            trigger OnValidate()
                            begin
                                Validations += 1;
                            end;
                        }
                    }
                }
                field(Mid; MidVar) { ApplicationArea = All; }
                field(Count; Validations) { ApplicationArea = All; }
            }
        }
    }

    var
        PlainVar: Enum "LT RqBlank Ext";
        CheckedVar: Enum "LT RqBlank Ext";
        MidVar: Enum "LT RqBlank Mid";
        Validations: Integer;

    trigger OnPreReport()
    begin
        Message('%1|%2|%3|%4', PlainVar.AsInteger(), CheckedVar.AsInteger(), MidVar.AsInteger(), Validations);
    end;
}

// local object: the same control on the request page of a report that is not processing only
report 69865 "LT RqBlank Dataset Report"
{
    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(NumberValue; Number) { }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Plain; PlainVar) { ApplicationArea = All; }
            }
        }
    }

    var
        PlainVar: Enum "LT RqBlank Ext";
}

// local object: the blank member has a name that is not blank
enum 69866 "LT RqBlank Named"
{
    Extensible = true;

    value(0; None) { Caption = ' '; }
    value(1; Alpha) { Caption = 'Alpha'; }
}

// local object: the blank member is declared after the other one
enum 69867 "LT RqBlank After"
{
    Extensible = true;

    value(1; Alpha) { Caption = 'Alpha'; }
    value(0; " ") { Caption = ' '; }
}

// local object: an enum that is not extensible
enum 69868 "LT RqBlank Closed"
{
    Extensible = false;

    value(0; " ") { Caption = ' '; }
    value(1; Alpha) { Caption = 'Alpha'; }
}

// local object: the blank member has ordinal 2
enum 69869 "LT RqBlank Two"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha'; }
    value(2; " ") { Caption = ' '; }
}

// local object: the blank member has ordinal 1000
enum 69870 "LT RqBlank Large"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha'; }
    value(1000; " ") { Caption = ' '; }
}

// local object: an enum whose blank member an extension of the same app adds
enum 69871 "LT RqBlank Extended"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha'; }
}

// local object: adds the blank member to the enum above
enumextension 69866 "LT RqBlank Adds Blank" extends "LT RqBlank Extended"
{
    value(69866; " ") { Caption = ' '; }
}

// local object: adds a blank member to the support app's enum
enumextension 69867 "LT RqBlank Adds Blank Other" extends "LT RqBlank Other App"
{
    value(69867; " ") { Caption = ' '; }
}

// local object: request page controls over one enum per shape of the blank member
report 69866 "LT RqBlank Shapes"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Named; NamedVar) { ApplicationArea = All; }
                field(After; AfterVar) { ApplicationArea = All; }
                field(Closed; ClosedVar) { ApplicationArea = All; }
                field(Two; TwoVar) { ApplicationArea = All; }
                field(Large; LargeVar) { ApplicationArea = All; }
                field(Extended; ExtendedVar) { ApplicationArea = All; }
                field(OtherApp; OtherAppVar) { ApplicationArea = All; }
            }
        }
    }

    var
        NamedVar: Enum "LT RqBlank Named";
        AfterVar: Enum "LT RqBlank After";
        ClosedVar: Enum "LT RqBlank Closed";
        TwoVar: Enum "LT RqBlank Two";
        LargeVar: Enum "LT RqBlank Large";
        ExtendedVar: Enum "LT RqBlank Extended";
        OtherAppVar: Enum "LT RqBlank Other App";

    trigger OnPreReport()
    begin
        Message('%1|%2|%3|%4|%5|%6|%7', NamedVar.AsInteger(), AfterVar.AsInteger(), ClosedVar.AsInteger(), TwoVar.AsInteger(), LargeVar.AsInteger(), ExtendedVar.AsInteger(), OtherAppVar.AsInteger());
    end;
}

codeunit 69864 "LT RqBlank Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mode: Text;

    // CLAIM: one space into controls at their start value runs OnValidate and leaves the blank member; a blank that is not the first member is selected.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure TestRequestPage_SetValue_OneSpaceFromTheStartValue_SelectsBlank()
    begin
        Run('start');
        Observer.Expect('before', '[ ][ ][First] 0');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 1');
        Observer.Expect('report reads', '0|0|1|1');
        Observer.Verify();
    end;

    // CLAIM: one space after another member selects the blank member, and the report reads its ordinal.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure TestRequestPage_SetValue_OneSpaceFromOtherMember_SelectsBlank()
    begin
        Run('changed');
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('report reads', '0|0|1|2');
        Observer.Verify();
    end;

    // CLAIM: two spaces select the blank member as one does.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure TestRequestPage_SetValue_TwoSpacesFromOtherMember_SelectsBlank()
    begin
        Run('two');
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('report reads', '0|0|1|2');
        Observer.Verify();
    end;

    // CLAIM: the same through RunModal on a report variable.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure TestRequestPage_SetValue_OneSpaceUnderRunModal_SelectsBlank()
    var
        Choices: Report "LT RqBlank Report";
    begin
        Clear(Observer);
        Mode := 'changed';
        Choices.RunModal();
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('report reads', '0|0|1|2');
        Observer.Verify();
    end;

    // CLAIM: RunRequestPage returns the ordinals of the blank members.
    [Test]
    [HandlerFunctions('Handler')]
    procedure TestRequestPage_SetValue_OneSpaceUnderRunRequestPage_ReturnsBlank()
    var
        Parameters: Text;
    begin
        Clear(Observer);
        Mode := 'changed';
        Parameters := Report.RunRequestPage(Report::"LT RqBlank Report");
        Observer.Observe('returned', Parameters);
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('returned', '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RqBlank Report" id="69864"><Options><Field name="PlainVar">0</Field><Field name="CheckedVar">0</Field><Field name="MidVar">1</Field><Field name="Validations">2</Field></Options></ReportParameters>');
        Observer.Verify();
    end;

    // CLAIM: the same on the request page of a report with a dataset.
    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure TestRequestPage_SetValue_OneSpaceOnADatasetReport_SelectsBlank()
    var
        Parameters: Text;
    begin
        Clear(Observer);
        Parameters := Report.RunRequestPage(Report::"LT RqBlank Dataset Report");
        Observer.Observe('returned', Parameters);
        Observer.Expect('before', '[First]');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('after', '[ ]');
        Observer.Expect('returned', '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RqBlank Dataset Report" id="69865"><Options><Field name="PlainVar">0</Field></Options><DataItems><DataItem name="Number">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    // CLAIM: one space selects the blank member whatever its name, position, ordinal, extensibility and declaring object.
    [Test]
    [HandlerFunctions('ShapesHandler,Reads')]
    procedure TestRequestPage_SetValue_OneSpaceForEveryBlankShape_SelectsBlank()
    begin
        Clear(Observer);
        Mode := 'one';
        Report.Run(Report::"LT RqBlank Shapes");
        Observer.Expect('Named', '[ ]');
        Observer.Expect('After', '[ ]');
        Observer.Expect('Closed', '[ ]');
        Observer.Expect('Two', '[ ]');
        Observer.Expect('Large', '[ ]');
        Observer.Expect('Extended', '[ ]');
        Observer.Expect('OtherApp', '[ ]');
        Observer.Expect('report reads', '0|0|0|2|1000|69866|69867');
        Observer.Verify();
    end;

    // CLAIM: ten spaces select the blank member of each of these shapes as one space does.
    [Test]
    [HandlerFunctions('ShapesHandler,Reads')]
    procedure TestRequestPage_SetValue_TenSpacesForEveryBlankShape_SelectsBlank()
    begin
        Clear(Observer);
        Mode := 'ten';
        Report.Run(Report::"LT RqBlank Shapes");
        Observer.Expect('Named', '[ ]');
        Observer.Expect('After', '[ ]');
        Observer.Expect('Closed', '[ ]');
        Observer.Expect('Two', '[ ]');
        Observer.Expect('Large', '[ ]');
        Observer.Expect('Extended', '[ ]');
        Observer.Expect('OtherApp', '[ ]');
        Observer.Expect('report reads', '0|0|0|2|1000|69866|69867');
        Observer.Verify();
    end;

    local procedure Run(NewMode: Text)
    begin
        Clear(Observer);
        Mode := NewMode;
        Report.Run(Report::"LT RqBlank Report");
    end;

    [RequestPageHandler]
    procedure Handler(var Page: TestRequestPage "LT RqBlank Report")
    var
        Spaces: Text;
    begin
        if Mode <> 'start' then begin
            Page.Plain.SetValue('First');
            Page.Checked.SetValue('First');
            Page.Mid.SetValue('Second');
        end;
        Observer.Observe('before', All(Page));
        if Mode = 'two' then
            Spaces := '  '
        else
            Spaces := ' ';
        if Mode = 'changed' then
            Note('Plain', TrySetLiteral(Page))
        else
            Note('Plain', TrySet(Page, 'Plain', Spaces));
        Note('Checked', TrySet(Page, 'Checked', Spaces));
        Note('Mid', TrySet(Page, 'Mid', Spaces));
        Observer.Observe('after', All(Page));
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DatasetHandler(var Page: TestRequestPage "LT RqBlank Dataset Report")
    begin
        Page.Plain.SetValue('First');
        Observer.Observe('before', '[' + Page.Plain.Value() + ']');
        if TrySetDataset(Page) then
            Observer.Observe('Plain', 'ok')
        else
            Observer.ObserveError('Plain');
        Observer.Observe('after', '[' + Page.Plain.Value() + ']');
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure ShapesHandler(var Page: TestRequestPage "LT RqBlank Shapes")
    var
        Name: Text;
        Names: List of [Text];
    begin
        Names.Add('Named');
        Names.Add('After');
        Names.Add('Closed');
        Names.Add('Two');
        Names.Add('Large');
        Names.Add('Extended');
        Names.Add('OtherApp');
        foreach Name in Names do
            if TrySetShape(Page, Name, 'Alpha') then
                if TrySetShape(Page, Name, PadStr('', SpaceCount())) then
                    Observer.Observe(Name, '[' + Shape(Page, Name) + ']')
                else
                    Observer.ObserveError(Name)
            else
                Observer.ObserveError(Name + ' Alpha');
        Page.OK().Invoke();
    end;

    local procedure SpaceCount(): Integer
    begin
        if Mode = 'ten' then
            exit(10);
        exit(1);
    end;

    [TryFunction]
    local procedure TrySetShape(var Page: TestRequestPage "LT RqBlank Shapes"; Name: Text; Input: Text)
    begin
        case Name of
            'Named':
                Page.Named.SetValue(Input);
            'After':
                Page.After.SetValue(Input);
            'Closed':
                Page.Closed.SetValue(Input);
            'Two':
                Page.Two.SetValue(Input);
            'Large':
                Page.Large.SetValue(Input);
            'Extended':
                Page.Extended.SetValue(Input);
            'OtherApp':
                Page.OtherApp.SetValue(Input);
        end;
    end;

    local procedure Shape(var Page: TestRequestPage "LT RqBlank Shapes"; Name: Text): Text
    begin
        case Name of
            'Named':
                exit(Page.Named.Value());
            'After':
                exit(Page.After.Value());
            'Closed':
                exit(Page.Closed.Value());
            'Two':
                exit(Page.Two.Value());
            'Large':
                exit(Page.Large.Value());
            'Extended':
                exit(Page.Extended.Value());
            'OtherApp':
                exit(Page.OtherApp.Value());
        end;
    end;

    [MessageHandler]
    procedure Reads(Message: Text[1024])
    begin
        Observer.Observe('report reads', Message);
    end;

    [TryFunction]
    local procedure TrySet(var Page: TestRequestPage "LT RqBlank Report"; Control: Text; Input: Text)
    begin
        case Control of
            'Plain':
                Page.Plain.SetValue(Input);
            'Checked':
                Page.Checked.SetValue(Input);
            'Mid':
                Page.Mid.SetValue(Input);
        end;
    end;

    [TryFunction]
    local procedure TrySetLiteral(var Page: TestRequestPage "LT RqBlank Report")
    begin
        Page.Plain.SetValue(' ');
    end;

    [TryFunction]
    local procedure TrySetDataset(var Page: TestRequestPage "LT RqBlank Dataset Report")
    begin
        Page.Plain.SetValue(' ');
    end;

    local procedure Note(Control: Text; Done: Boolean)
    begin
        if Done then
            Observer.Observe(Control, 'ok')
        else
            Observer.ObserveError(Control);
    end;

    local procedure All(var Page: TestRequestPage "LT RqBlank Report"): Text
    begin
        exit('[' + Page.Plain.Value() + '][' + Page.Checked.Value() + '][' + Page.Mid.Value() + '] ' + Page.Count.Value());
    end;
}
