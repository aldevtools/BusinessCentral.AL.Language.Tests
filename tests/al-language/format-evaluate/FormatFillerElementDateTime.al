// Format of a Date (5 March 2016) and a Time (09:05:07) with <Filler Character,..> elements, one cell per test.
// Measured on BC 28.5. d1 to d4 and d7 pass the typed Date to Format; d5, d6 and the Time cells pass a Variant.
codeunit 74167 "FormatFillerElement DateTime"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure DayStar()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2016);
        Assert.AreEqual('5|', Format(Value, 0, '<Day><Filler Character,*>|'), '<Day><Filler Character,*>|');
    end;

    [Test]
    procedure DayFourStar()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2016);
        Assert.AreEqual('***5|', Format(Value, 0, '<Day,4><Filler Character,*>|'), '<Day,4><Filler Character,*>|');
    end;

    [Test]
    procedure DayFourStarBarMonth()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2016);
        Assert.AreEqual('***5|0003|', Format(Value, 0, '<Day,4><Filler Character,*>|<Month,4>|'), '<Day,4><Filler Character,*>|<Month,4>|');
    end;

    [Test]
    procedure BarDayFourDashStar()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2016);
        Assert.AreEqual('|0005-|', Format(Value, 0, '|<Day,4>-<Filler Character,*>|'), '|<Day,4>-<Filler Character,*>|');
    end;

    [Test]
    procedure MonthTextStar()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2016);
        Cell(Value, '<Month Text,8><Filler Character,*>|', 'March***|');
    end;

    [Test]
    procedure Year4SixStar()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2016);
        Cell(Value, '<Year4,6><Filler Character,*>|', '**2016|');
    end;

    [Test]
    procedure DayHashMonthStar()
    var
        Value: Date;
    begin
        Value := DMY2Date(5, 3, 2016);
        Assert.AreEqual('###5***3|', Format(Value, 0, '<Day,4><Filler Character,#><Month,4><Filler Character,*>|'), '<Day,4><Filler Character,#><Month,4><Filler Character,*>|');
    end;

    [Test]
    procedure Hours24Star()
    var
        Value: Time;
    begin
        Value := 090507T;
        Cell(Value, '<Hours24><Filler Character,*>|', '9|');
    end;

    [Test]
    procedure Hours24FourStar()
    var
        Value: Time;
    begin
        Value := 090507T;
        Cell(Value, '<Hours24,4><Filler Character,*>|', '***9|');
    end;

    [Test]
    procedure Hours24StarMinutes()
    var
        Value: Time;
    begin
        Value := 090507T;
        Cell(Value, '<Hours24,4>:<Filler Character,*><Minutes,4>|', '   9:0005|');
    end;

    [Test]
    procedure Hours24MinutesStar()
    var
        Value: Time;
    begin
        Value := 090507T;
        Cell(Value, '<Hours24,2>:<Minutes,4><Filler Character,*>|', ' 9:***5|');
    end;

    local procedure Cell(Value: Variant; FormatString: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Format(Value, 0, FormatString), FormatString);
    end;
}
