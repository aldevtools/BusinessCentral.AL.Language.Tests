// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-asdate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the pages under test bind Integer, BigInteger and Time variables whose values the test writes or opens with.
// Probe: what TestPage field AsDate() answers or raises for a control that holds a whole number, over a dense series of
//   numbers (al-runner 11458), and what AsDateTime() answers for a Time at the ends of a day. Follows
//   TestPageAsConversionVars.al, where 1 and 1000 give a date, 0 gives none and 5 and -5 raise.
// Not measured: a session time zone other than UTC (a background session cannot open a TestPage).
// BC versions: 27-29

page 69655 "LT ADS Numbers"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'LT ADS Numbers';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Num; Num) { ApplicationArea = All; }
                field(BigNum; BigNum) { ApplicationArea = All; }
            }
        }
    }

    var
        Num: Integer;
        BigNum: BigInteger;
}

codeunit 69655 "LT ADS Series Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT ADS Numbers";

    [Test]
    procedure TestField_AsDate_WholeSeries_MinusTenToTwenty()
    begin
        Series('-10,-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_MinusTenToTwenty_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_MinusTenToTwenty_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_TwentyOneToSeventy()
    begin
        Series('21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_TwentyOneToSeventy_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_TwentyOneToSeventy_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundHundreds()
    begin
        Series('71,72,99,100,101,102,103,104,105,110,111,112,120,121,122,123,127,128,129,130,131,132,199,200,201,202,203,204,205,228,229,230,231,232,255,256,257');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundHundreds_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundHundreds_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundThousands()
    begin
        Series('300,301,310,311,312,313,365,366,367,400,401,499,500,501,600,601,700,731,800,900,999,1000,1001,1002,1011,1012,1022,1023,1024,1025,1100,1101,1201,1230,1231,1232,1300,1301');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundThousands_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundThousands_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_Large()
    begin
        Series('2000,2001,2023,2024,2228,2229,3000,3101,3600,5000,9999,10000,10001,10101,10102,11231,12000,12311,32767,32768,36500,65535,65536,100000,101000,1000000,1010001,3652058,3652059,10000000,20240101,86400000,2147483647');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_Large_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_Large_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LargeNegative()
    begin
        Series('-11,-12,-20,-99,-100,-101,-365,-999,-1000,-1001,-10000,-100000,-2147483647');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LargeNegative_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LargeNegative_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdge()
    begin
        Series('730,731,732,733,734,735,736,737,738,739,740,741,742,743,744,745,746,747,748,749,750,751,752,753,754,755,756,757,758,759,760,761,762,763,764,765,766,767,768,769');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdge_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdge_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdge_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdgeRest()
    begin
        Series('770,771,772,773,774,775,776,777,778,779,780,781,782,783,784,785,786,787,788,789,790,791,792,793,794,795,796,797,798,799,800,801,802,803,804,805');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdgeRest_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdgeRest_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdgeRest_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_UpperEdge()
    begin
        Series('3652060,3652061,4000000,5000000,6000000,7000000,7304000,7304845,7304846,7304847,7304848,7304849,7304850,7304851,7304852,7304853,7304854,7304855,7304856,7305000,7400000,8000000,9000000,9999999');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_UpperEdge_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_UpperEdge_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_UpperEdge_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_MoreMidRange()
    begin
        Series('100001,100002,1234567,1234568,2000001,3000000,3333333,5555555');
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_MoreMidRange_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_MoreMidRange_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_MoreMidRange_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeBig_ResultPerValue()
    var
        Value: BigInteger;
        Item: Text;
    begin
        P.OpenView();
        foreach Item in '0,1,5,1000,2147483647,2147483648,3000000000,-1,-3000000000'.Split(',') do begin
            Evaluate(Value, Item, 9);
            P.BigNum.SetValue(Value);
            ReadBig(Item);
        end;
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_AsDate_WholeBig_ResultPerValue_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDate_WholeBig_ResultPerValue_More2()
    begin
        Observer.More();
    end;

    local procedure Series(Numbers: Text)
    var
        Item: Text;
        Value: Integer;
    begin
        P.OpenView();
        foreach Item in Numbers.Split(',') do begin
            Evaluate(Value, Item, 9);
            P.Num.SetValue(Value);
            Read(Item);
        end;
        P.Close();
        Observer.Finish();
    end;

    local procedure Read(Item: Text)
    var
        Answer: Text;
    begin
        if TryNum(Answer) then
            Observer.Observe(Item, 'ok ' + Answer)
        else
            ObserveRaised(Item);
    end;

    local procedure ReadBig(Item: Text)
    var
        Answer: Text;
    begin
        if TryBig(Answer) then
            Observer.Observe(Item, 'ok ' + Answer)
        else
            ObserveRaised(Item);
    end;

    // The code alone for the known DateInvalid, so that a series fits few pieces; any other error with its text.
    local procedure ObserveRaised(Item: Text)
    begin
        if GetLastErrorCode() = 'DateInvalid' then begin
            Observer.Observe(Item, 'DateInvalid');
            ClearLastError();
        end else
            Observer.ObserveError(Item);
    end;

    [TryFunction]
    local procedure TryNum(var Answer: Text)
    begin
        Answer := Describe(P.Num.AsDate());
    end;

    // The date, and whether BC holds it as a closing date.
    local procedure Describe(Value: Date): Text
    begin
        if (Value <> 0D) and (Value <> NormalDate(Value)) then
            exit(Format(NormalDate(Value), 0, 9) + ' closing');
        exit(Format(Value, 0, 9));
    end;

    [TryFunction]
    local procedure TryBig(var Answer: Text)
    begin
        Answer := Describe(P.BigNum.AsDate());
    end;
}

page 69656 "LT ADS Times"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'LT ADS Times';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TimeMidnight; TimeMidnight) { ApplicationArea = All; }
                field(TimeEarly; TimeEarly) { ApplicationArea = All; }
                field(TimeLate; TimeLate) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TimeMidnight := 000000T;
        TimeEarly := 000000.001T;
        TimeLate := 235959.999T;
    end;

    var
        TimeMidnight: Time;
        TimeEarly: Time;
        TimeLate: Time;
}

codeunit 69656 "LT ADS Time Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT ADS Times";

    [Test]
    procedure TestField_AsDateTime_TimeAtDayEnds_ResultPerValue()
    begin
        P.OpenView();
        Read('TimeMidnight');
        Read('TimeEarly');
        Read('TimeLate');
        P.Close();
        Observer.Finish();
    end;

    local procedure Read(Which: Text)
    var
        Answer: Text;
    begin
        if TryRead(Which, Answer) then
            Observer.Observe(Which, 'ok ' + Answer)
        else
            Observer.ObserveError(Which);
    end;

    [TryFunction]
    local procedure TryRead(Which: Text; var Answer: Text)
    begin
        case Which of
            'TimeMidnight':
                Answer := P.TimeMidnight.Value() + ' ' + Format(P.TimeMidnight.AsDateTime(), 0, 9);
            'TimeEarly':
                Answer := P.TimeEarly.Value() + ' ' + Format(P.TimeEarly.AsDateTime(), 0, 9);
            'TimeLate':
                Answer := P.TimeLate.Value() + ' ' + Format(P.TimeLate.AsDateTime(), 0, 9);
        end;
    end;
}
