// <Filler Character,..> behind further elements of a Date (5 March 2026, a Thursday) and a Time (14:35:47.123), and beside
// it: the filler alone on an Option, element codes with a width and XML content on a FieldClass value.
// The Date and Time cells were measured on BC 28.5.
codeunit 74169 "FormatFillerElement Moments"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure MonthElements()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2026);
        Cell(Value, '<Month,4><Filler Character,*>|', '**3|');
        Cell(Value, '<Month,4><Filler Character,#>|', '#3#|');
        Cell(Value, '<Month Text,7><Filler Character,*>|', 'March**|');
        Cell(Value, '<Month Text,4><Filler Character,*>|', 'Marc|');
    end;

    [Test]
    procedure WeekAndWeekdayElements()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2026);
        Cell(Value, '<Week,4><Filler Character,*>|', '**10|');
        Cell(Value, '<Weekday,3><Filler Character,*>|', '**4|');
        Cell(Value, '<Weekday Text,10><Filler Character,*>|', 'Thursday**|');
        Cell(Value, '<Week Year,4><Filler Character,*>|', '**26|');
        Cell(Value, '<Week Year4,6><Filler Character,*>|', '**2026|');
    end;

    [Test]
    procedure QuarterAndYearElements()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2026);
        Cell(Value, '<Quarter,3><Filler Character,#>|', '#1#|');
        Cell(Value, '<Year4,6><Filler Character,#>|', '#2026#|');
        Cell(ClosingDate(Value), '<Day,3><Filler Character,*>|', '**5|');
    end;

    [Test]
    procedure TimeElements()
    var
        Value: Time;
    begin
        Value := 143547.123T;
        Cell(Value, '<Hours12,3><Filler Character,*>|', '**2|');
        Cell(Value, '<Minutes,4><Filler Character,*>|', '**35|');
        Cell(Value, '<Seconds,4><Filler Character, >|', '  47|');
        Cell(Value, '<Second dec,6><Filler Character,*>|', '.123**|');
        Cell(Value, '<Thousands,5><Filler Character,*>|', '**123|');
        Cell(Value, '<AM/PM,4><Filler Character,*>|', 'PM**|');
    end;

    [Test]
    procedure FillerAloneOnAnOption()
    var
        Own: Option Normal,FlowField,FlowFilter;
        Value: Variant;
    begin
        Own := Own::FlowField;
        Assert.AreEqual('', Format(Own, 0, '<Filler Character,*>'), 'option variable');
        Assert.AreEqual('', Format(FieldClass::FlowField, 0, '<Filler Character,*>'), 'FieldClass literal');
        Value := FieldClass::FlowFilter;
        Assert.AreEqual('', Format(Value, 0, '<Filler Character,*>'), 'FieldClass in a Variant');
    end;

    [Test]
    procedure ElementCodesWithAWidthRaiseOnFieldClass()
    var
        Value: Variant;
        Result: Text;
    begin
        Value := FieldClass::FlowFilter;
        asserterror Result := Format(Value, 0, '<Number,3>');
        asserterror Result := Format(Value, 0, '<Text,3>');
    end;

    [Test]
    procedure FieldClassAsXmlContentIsTheName()
    var
        Element: XmlElement;
    begin
        Element := XmlElement.Create('n', '', FieldClass::FlowField);
        Assert.AreEqual('FlowField', Element.InnerText(), 'Create');
        Element := XmlElement.Create('n');
        Element.Add(FieldClass::FlowFilter);
        Assert.AreEqual('FlowFilter', Element.InnerText(), 'Add');
    end;

    local procedure Cell(Value: Variant; FormatString: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Format(Value, 0, FormatString), FormatString);
    end;
}
