// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-asdate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the pages under test bind Integer and BigInteger variables whose values the test writes.
// Probe: what TestPage field AsDate() answers or raises for a control that holds a whole number, over a series of
//   numbers (al-runner 11458). Follows TestPageAsConversionVars.al.
// Result: asserted; the values of the observe rounds, the same on 27.5, 28.5 and 29.0. In every number measured:
//   0 gives 0D; 1 and 2 give 0001-01-02; 737..7304850 give 0001-01-01 plus (number / 2 rounded up) - 367 days, an
//   even number as the closing date of that day; every other number in the Int32
//   range raises DateInvalid. A BigInteger outside the Int32
//   range raises AL:Overflow.
// Not measured: the numbers between the cells; other control types.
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
    // CLAIM: 0 gives 0D, 1 and 2 give 0001-01-02, and -10..-1 and 3..20 raise DateInvalid.
    begin
        Series('-10,-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20');
        Observer.Expect('-10', 'DateInvalid');
        Observer.Expect('-9', 'DateInvalid');
        Observer.Expect('-8', 'DateInvalid');
        Observer.Expect('-7', 'DateInvalid');
        Observer.Expect('-6', 'DateInvalid');
        Observer.Expect('-5', 'DateInvalid');
        Observer.Expect('-4', 'DateInvalid');
        Observer.Expect('-3', 'DateInvalid');
        Observer.Expect('-2', 'DateInvalid');
        Observer.Expect('-1', 'DateInvalid');
        Observer.Expect('0', 'ok 0D');
        Observer.Expect('1', 'ok 0001-01-02');
        Observer.Expect('2', 'ok 0001-01-02');
        Observer.Expect('3', 'DateInvalid');
        Observer.Expect('4', 'DateInvalid');
        Observer.Expect('5', 'DateInvalid');
        Observer.Expect('6', 'DateInvalid');
        Observer.Expect('7', 'DateInvalid');
        Observer.Expect('8', 'DateInvalid');
        Observer.Expect('9', 'DateInvalid');
        Observer.Expect('10', 'DateInvalid');
        Observer.Expect('11', 'DateInvalid');
        Observer.Expect('12', 'DateInvalid');
        Observer.Expect('13', 'DateInvalid');
        Observer.Expect('14', 'DateInvalid');
        Observer.Expect('15', 'DateInvalid');
        Observer.Expect('16', 'DateInvalid');
        Observer.Expect('17', 'DateInvalid');
        Observer.Expect('18', 'DateInvalid');
        Observer.Expect('19', 'DateInvalid');
        Observer.Expect('20', 'DateInvalid');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_TwentyOneToSeventy()
    // CLAIM: 21..70 raise DateInvalid.
    begin
        Series('21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70');
        Observer.Expect('21', 'DateInvalid');
        Observer.Expect('22', 'DateInvalid');
        Observer.Expect('23', 'DateInvalid');
        Observer.Expect('24', 'DateInvalid');
        Observer.Expect('25', 'DateInvalid');
        Observer.Expect('26', 'DateInvalid');
        Observer.Expect('27', 'DateInvalid');
        Observer.Expect('28', 'DateInvalid');
        Observer.Expect('29', 'DateInvalid');
        Observer.Expect('30', 'DateInvalid');
        Observer.Expect('31', 'DateInvalid');
        Observer.Expect('32', 'DateInvalid');
        Observer.Expect('33', 'DateInvalid');
        Observer.Expect('34', 'DateInvalid');
        Observer.Expect('35', 'DateInvalid');
        Observer.Expect('36', 'DateInvalid');
        Observer.Expect('37', 'DateInvalid');
        Observer.Expect('38', 'DateInvalid');
        Observer.Expect('39', 'DateInvalid');
        Observer.Expect('40', 'DateInvalid');
        Observer.Expect('41', 'DateInvalid');
        Observer.Expect('42', 'DateInvalid');
        Observer.Expect('43', 'DateInvalid');
        Observer.Expect('44', 'DateInvalid');
        Observer.Expect('45', 'DateInvalid');
        Observer.Expect('46', 'DateInvalid');
        Observer.Expect('47', 'DateInvalid');
        Observer.Expect('48', 'DateInvalid');
        Observer.Expect('49', 'DateInvalid');
        Observer.Expect('50', 'DateInvalid');
        Observer.Expect('51', 'DateInvalid');
        Observer.Expect('52', 'DateInvalid');
        Observer.Expect('53', 'DateInvalid');
        Observer.Expect('54', 'DateInvalid');
        Observer.Expect('55', 'DateInvalid');
        Observer.Expect('56', 'DateInvalid');
        Observer.Expect('57', 'DateInvalid');
        Observer.Expect('58', 'DateInvalid');
        Observer.Expect('59', 'DateInvalid');
        Observer.Expect('60', 'DateInvalid');
        Observer.Expect('61', 'DateInvalid');
        Observer.Expect('62', 'DateInvalid');
        Observer.Expect('63', 'DateInvalid');
        Observer.Expect('64', 'DateInvalid');
        Observer.Expect('65', 'DateInvalid');
        Observer.Expect('66', 'DateInvalid');
        Observer.Expect('67', 'DateInvalid');
        Observer.Expect('68', 'DateInvalid');
        Observer.Expect('69', 'DateInvalid');
        Observer.Expect('70', 'DateInvalid');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundHundreds()
    // CLAIM: the sampled numbers from 71 to 257 raise DateInvalid.
    begin
        Series('71,72,99,100,101,102,103,104,105,110,111,112,120,121,122,123,127,128,129,130,131,132,199,200,201,202,203,204,205,228,229,230,231,232,255,256,257');
        Observer.Expect('71', 'DateInvalid');
        Observer.Expect('72', 'DateInvalid');
        Observer.Expect('99', 'DateInvalid');
        Observer.Expect('100', 'DateInvalid');
        Observer.Expect('101', 'DateInvalid');
        Observer.Expect('102', 'DateInvalid');
        Observer.Expect('103', 'DateInvalid');
        Observer.Expect('104', 'DateInvalid');
        Observer.Expect('105', 'DateInvalid');
        Observer.Expect('110', 'DateInvalid');
        Observer.Expect('111', 'DateInvalid');
        Observer.Expect('112', 'DateInvalid');
        Observer.Expect('120', 'DateInvalid');
        Observer.Expect('121', 'DateInvalid');
        Observer.Expect('122', 'DateInvalid');
        Observer.Expect('123', 'DateInvalid');
        Observer.Expect('127', 'DateInvalid');
        Observer.Expect('128', 'DateInvalid');
        Observer.Expect('129', 'DateInvalid');
        Observer.Expect('130', 'DateInvalid');
        Observer.Expect('131', 'DateInvalid');
        Observer.Expect('132', 'DateInvalid');
        Observer.Expect('199', 'DateInvalid');
        Observer.Expect('200', 'DateInvalid');
        Observer.Expect('201', 'DateInvalid');
        Observer.Expect('202', 'DateInvalid');
        Observer.Expect('203', 'DateInvalid');
        Observer.Expect('204', 'DateInvalid');
        Observer.Expect('205', 'DateInvalid');
        Observer.Expect('228', 'DateInvalid');
        Observer.Expect('229', 'DateInvalid');
        Observer.Expect('230', 'DateInvalid');
        Observer.Expect('231', 'DateInvalid');
        Observer.Expect('232', 'DateInvalid');
        Observer.Expect('255', 'DateInvalid');
        Observer.Expect('256', 'DateInvalid');
        Observer.Expect('257', 'DateInvalid');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_AroundThousands()
    // CLAIM: the sampled numbers from 300 to 731 raise DateInvalid, and those from 800 to 1301 give the date 0001-01-01 plus (number / 2 rounded up) - 367 days, closing for an even number.
    begin
        Series('300,301,310,311,312,313,365,366,367,400,401,499,500,501,600,601,700,731,800,900,999,1000,1001,1002,1011,1012,1022,1023,1024,1025,1100,1101,1201,1230,1231,1232,1300,1301');
        Observer.Expect('300', 'DateInvalid');
        Observer.Expect('301', 'DateInvalid');
        Observer.Expect('310', 'DateInvalid');
        Observer.Expect('311', 'DateInvalid');
        Observer.Expect('312', 'DateInvalid');
        Observer.Expect('313', 'DateInvalid');
        Observer.Expect('365', 'DateInvalid');
        Observer.Expect('366', 'DateInvalid');
        Observer.Expect('367', 'DateInvalid');
        Observer.Expect('400', 'DateInvalid');
        Observer.Expect('401', 'DateInvalid');
        Observer.Expect('499', 'DateInvalid');
        Observer.Expect('500', 'DateInvalid');
        Observer.Expect('501', 'DateInvalid');
        Observer.Expect('600', 'DateInvalid');
        Observer.Expect('601', 'DateInvalid');
        Observer.Expect('700', 'DateInvalid');
        Observer.Expect('731', 'DateInvalid');
        Observer.Expect('800', 'ok 0001-02-03 closing');
        Observer.Expect('900', 'ok 0001-03-25 closing');
        Observer.Expect('999', 'ok 0001-05-14');
        Observer.Expect('1000', 'ok 0001-05-14 closing');
        Observer.Expect('1001', 'ok 0001-05-15');
        Observer.Expect('1002', 'ok 0001-05-15 closing');
        Observer.Expect('1011', 'ok 0001-05-20');
        Observer.Expect('1012', 'ok 0001-05-20 closing');
        Observer.Expect('1022', 'ok 0001-05-25 closing');
        Observer.Expect('1023', 'ok 0001-05-26');
        Observer.Expect('1024', 'ok 0001-05-26 closing');
        Observer.Expect('1025', 'ok 0001-05-27');
        Observer.Expect('1100', 'ok 0001-07-03 closing');
        Observer.Expect('1101', 'ok 0001-07-04');
        Observer.Expect('1201', 'ok 0001-08-23');
        Observer.Expect('1230', 'ok 0001-09-06 closing');
        Observer.Expect('1231', 'ok 0001-09-07');
        Observer.Expect('1232', 'ok 0001-09-07 closing');
        Observer.Expect('1300', 'ok 0001-10-11 closing');
        Observer.Expect('1301', 'ok 0001-10-12');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_Large()
    // CLAIM: the sampled numbers from 2000 to 3652059 give the date 0001-01-01 plus (number / 2 rounded up) - 367 days, closing for an even number; 10000000, 20240101, 86400000 and 2147483647 raise DateInvalid.
    begin
        Series('2000,2001,2023,2024,2228,2229,3000,3101,3600,5000,9999,10000,10001,10101,10102,11231,12000,12311,32767,32768,36500,65535,65536,100000,101000,1000000,1010001,3652058,3652059,10000000,20240101,86400000,2147483647');
        Observer.Expect('2000', 'ok 0002-09-26 closing');
        Observer.Expect('2001', 'ok 0002-09-27');
        Observer.Expect('2023', 'ok 0002-10-08');
        Observer.Expect('2024', 'ok 0002-10-08 closing');
        Observer.Expect('2228', 'ok 0003-01-18 closing');
        Observer.Expect('2229', 'ok 0003-01-19');
        Observer.Expect('3000', 'ok 0004-02-08 closing');
        Observer.Expect('3101', 'ok 0004-03-30');
        Observer.Expect('3600', 'ok 0004-12-04 closing');
        Observer.Expect('5000', 'ok 0006-11-04 closing');
        Observer.Expect('9999', 'ok 0013-09-08');
        Observer.Expect('10000', 'ok 0013-09-08 closing');
        Observer.Expect('10001', 'ok 0013-09-09');
        Observer.Expect('10101', 'ok 0013-10-29');
        Observer.Expect('10102', 'ok 0013-10-29 closing');
        Observer.Expect('11231', 'ok 0015-05-17');
        Observer.Expect('12000', 'ok 0016-06-04 closing');
        Observer.Expect('12311', 'ok 0016-11-07');
        Observer.Expect('32767', 'ok 0044-11-08');
        Observer.Expect('32768', 'ok 0044-11-08 closing');
        Observer.Expect('36500', 'ok 0049-12-18 closing');
        Observer.Expect('65535', 'ok 0089-09-17');
        Observer.Expect('65536', 'ok 0089-09-17 closing');
        Observer.Expect('100000', 'ok 0136-11-22 closing');
        Observer.Expect('101000', 'ok 0138-04-06 closing');
        Observer.Expect('1000000', 'ok 1368-12-13 closing');
        Observer.Expect('1010001', 'ok 1382-08-23');
        Observer.Expect('3652058', 'ok 4999-06-30 closing');
        Observer.Expect('3652059', 'ok 4999-07-01');
        Observer.Expect('10000000', 'DateInvalid');
        Observer.Expect('20240101', 'DateInvalid');
        Observer.Expect('86400000', 'DateInvalid');
        Observer.Expect('2147483647', 'DateInvalid');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LargeNegative()
    // CLAIM: the sampled negative numbers down to -2147483648 raise DateInvalid.
    begin
        Series('-11,-12,-20,-99,-100,-101,-365,-999,-1000,-1001,-10000,-100000,-2147483647,-2147483648');
        Observer.Expect('-11', 'DateInvalid');
        Observer.Expect('-12', 'DateInvalid');
        Observer.Expect('-20', 'DateInvalid');
        Observer.Expect('-99', 'DateInvalid');
        Observer.Expect('-100', 'DateInvalid');
        Observer.Expect('-101', 'DateInvalid');
        Observer.Expect('-365', 'DateInvalid');
        Observer.Expect('-999', 'DateInvalid');
        Observer.Expect('-1000', 'DateInvalid');
        Observer.Expect('-1001', 'DateInvalid');
        Observer.Expect('-10000', 'DateInvalid');
        Observer.Expect('-100000', 'DateInvalid');
        Observer.Expect('-2147483647', 'DateInvalid');
        Observer.Expect('-2147483648', 'DateInvalid');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdge()
    // CLAIM: 730..736 raise DateInvalid; 737 is 0001-01-03 and each following pair is one day later, the even number as its closing date.
    begin
        Series('730,731,732,733,734,735,736,737,738,739,740,741,742,743,744,745,746,747,748,749,750,751,752,753,754,755,756,757,758,759,760,761,762,763,764,765,766,767,768,769');
        Observer.Expect('730', 'DateInvalid');
        Observer.Expect('731', 'DateInvalid');
        Observer.Expect('732', 'DateInvalid');
        Observer.Expect('733', 'DateInvalid');
        Observer.Expect('734', 'DateInvalid');
        Observer.Expect('735', 'DateInvalid');
        Observer.Expect('736', 'DateInvalid');
        Observer.Expect('737', 'ok 0001-01-03');
        Observer.Expect('738', 'ok 0001-01-03 closing');
        Observer.Expect('739', 'ok 0001-01-04');
        Observer.Expect('740', 'ok 0001-01-04 closing');
        Observer.Expect('741', 'ok 0001-01-05');
        Observer.Expect('742', 'ok 0001-01-05 closing');
        Observer.Expect('743', 'ok 0001-01-06');
        Observer.Expect('744', 'ok 0001-01-06 closing');
        Observer.Expect('745', 'ok 0001-01-07');
        Observer.Expect('746', 'ok 0001-01-07 closing');
        Observer.Expect('747', 'ok 0001-01-08');
        Observer.Expect('748', 'ok 0001-01-08 closing');
        Observer.Expect('749', 'ok 0001-01-09');
        Observer.Expect('750', 'ok 0001-01-09 closing');
        Observer.Expect('751', 'ok 0001-01-10');
        Observer.Expect('752', 'ok 0001-01-10 closing');
        Observer.Expect('753', 'ok 0001-01-11');
        Observer.Expect('754', 'ok 0001-01-11 closing');
        Observer.Expect('755', 'ok 0001-01-12');
        Observer.Expect('756', 'ok 0001-01-12 closing');
        Observer.Expect('757', 'ok 0001-01-13');
        Observer.Expect('758', 'ok 0001-01-13 closing');
        Observer.Expect('759', 'ok 0001-01-14');
        Observer.Expect('760', 'ok 0001-01-14 closing');
        Observer.Expect('761', 'ok 0001-01-15');
        Observer.Expect('762', 'ok 0001-01-15 closing');
        Observer.Expect('763', 'ok 0001-01-16');
        Observer.Expect('764', 'ok 0001-01-16 closing');
        Observer.Expect('765', 'ok 0001-01-17');
        Observer.Expect('766', 'ok 0001-01-17 closing');
        Observer.Expect('767', 'ok 0001-01-18');
        Observer.Expect('768', 'ok 0001-01-18 closing');
        Observer.Expect('769', 'ok 0001-01-19');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_LowerEdgeRest()
    // CLAIM: 770..805 continue the same dates, the even number as the closing date.
    begin
        Series('770,771,772,773,774,775,776,777,778,779,780,781,782,783,784,785,786,787,788,789,790,791,792,793,794,795,796,797,798,799,800,801,802,803,804,805');
        Observer.Expect('770', 'ok 0001-01-19 closing');
        Observer.Expect('771', 'ok 0001-01-20');
        Observer.Expect('772', 'ok 0001-01-20 closing');
        Observer.Expect('773', 'ok 0001-01-21');
        Observer.Expect('774', 'ok 0001-01-21 closing');
        Observer.Expect('775', 'ok 0001-01-22');
        Observer.Expect('776', 'ok 0001-01-22 closing');
        Observer.Expect('777', 'ok 0001-01-23');
        Observer.Expect('778', 'ok 0001-01-23 closing');
        Observer.Expect('779', 'ok 0001-01-24');
        Observer.Expect('780', 'ok 0001-01-24 closing');
        Observer.Expect('781', 'ok 0001-01-25');
        Observer.Expect('782', 'ok 0001-01-25 closing');
        Observer.Expect('783', 'ok 0001-01-26');
        Observer.Expect('784', 'ok 0001-01-26 closing');
        Observer.Expect('785', 'ok 0001-01-27');
        Observer.Expect('786', 'ok 0001-01-27 closing');
        Observer.Expect('787', 'ok 0001-01-28');
        Observer.Expect('788', 'ok 0001-01-28 closing');
        Observer.Expect('789', 'ok 0001-01-29');
        Observer.Expect('790', 'ok 0001-01-29 closing');
        Observer.Expect('791', 'ok 0001-01-30');
        Observer.Expect('792', 'ok 0001-01-30 closing');
        Observer.Expect('793', 'ok 0001-01-31');
        Observer.Expect('794', 'ok 0001-01-31 closing');
        Observer.Expect('795', 'ok 0001-02-01');
        Observer.Expect('796', 'ok 0001-02-01 closing');
        Observer.Expect('797', 'ok 0001-02-02');
        Observer.Expect('798', 'ok 0001-02-02 closing');
        Observer.Expect('799', 'ok 0001-02-03');
        Observer.Expect('800', 'ok 0001-02-03 closing');
        Observer.Expect('801', 'ok 0001-02-04');
        Observer.Expect('802', 'ok 0001-02-04 closing');
        Observer.Expect('803', 'ok 0001-02-05');
        Observer.Expect('804', 'ok 0001-02-05 closing');
        Observer.Expect('805', 'ok 0001-02-06');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_UpperEdge()
    // CLAIM: 7304849 is 9999-12-31 and 7304850 its closing date; 7304851 and the sampled numbers above raise DateInvalid.
    begin
        Series('3652060,3652061,4000000,5000000,6000000,7000000,7304000,7304845,7304846,7304847,7304848,7304849,7304850,7304851,7304852,7304853,7304854,7304855,7304856,7305000,7400000,8000000,9000000,9999999');
        Observer.Expect('3652060', 'ok 4999-07-01 closing');
        Observer.Expect('3652061', 'ok 4999-07-02');
        Observer.Expect('4000000', 'ok 5475-10-24 closing');
        Observer.Expect('5000000', 'ok 6844-10-06 closing');
        Observer.Expect('6000000', 'ok 8213-09-20 closing');
        Observer.Expect('7000000', 'ok 9582-09-03 closing');
        Observer.Expect('7304000', 'ok 9998-11-01 closing');
        Observer.Expect('7304845', 'ok 9999-12-29');
        Observer.Expect('7304846', 'ok 9999-12-29 closing');
        Observer.Expect('7304847', 'ok 9999-12-30');
        Observer.Expect('7304848', 'ok 9999-12-30 closing');
        Observer.Expect('7304849', 'ok 9999-12-31');
        Observer.Expect('7304850', 'ok 9999-12-31 closing');
        Observer.Expect('7304851', 'DateInvalid');
        Observer.Expect('7304852', 'DateInvalid');
        Observer.Expect('7304853', 'DateInvalid');
        Observer.Expect('7304854', 'DateInvalid');
        Observer.Expect('7304855', 'DateInvalid');
        Observer.Expect('7304856', 'DateInvalid');
        Observer.Expect('7305000', 'DateInvalid');
        Observer.Expect('7400000', 'DateInvalid');
        Observer.Expect('8000000', 'DateInvalid');
        Observer.Expect('9000000', 'DateInvalid');
        Observer.Expect('9999999', 'DateInvalid');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeSeries_MoreMidRange()
    // CLAIM: further numbers from 100001 to 5555555 follow the same dates.
    begin
        Series('100001,100002,1234567,1234568,2000001,3000000,3333333,5555555');
        Observer.Expect('100001', 'ok 0136-11-23');
        Observer.Expect('100002', 'ok 0136-11-23 closing');
        Observer.Expect('1234567', 'ok 1690-01-23');
        Observer.Expect('1234568', 'ok 1690-01-23 closing');
        Observer.Expect('2000001', 'ok 2737-11-28');
        Observer.Expect('3000000', 'ok 4106-11-10 closing');
        Observer.Expect('3333333', 'ok 4563-03-06');
        Observer.Expect('5555555', 'ok 7605-04-18');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_AsDate_WholeBig_ResultPerValue()
    // CLAIM: the sampled BigInteger values inside the Int32 range answer as an Integer does, and 2147483648, 3000000000,
    //   -2147483649 and -3000000000 raise AL:Overflow.
    var
        Value: BigInteger;
        Item: Text;
    begin
        P.OpenView();
        foreach Item in '0,1,2,5,732,733,734,735,736,737,738,1000,7304849,7304850,7304851,2147483647,2147483648,3000000000,-1,-2147483648,-2147483649,-3000000000'.Split(',') do begin
            Evaluate(Value, Item, 9);
            P.BigNum.SetValue(Value);
            ReadBig(Item);
        end;
        P.Close();
        Observer.Expect('0', 'ok 0D');
        Observer.Expect('1', 'ok 0001-01-02');
        Observer.Expect('2', 'ok 0001-01-02');
        Observer.Expect('5', 'DateInvalid');
        Observer.Expect('732', 'DateInvalid');
        Observer.Expect('733', 'DateInvalid');
        Observer.Expect('734', 'DateInvalid');
        Observer.Expect('735', 'DateInvalid');
        Observer.Expect('736', 'DateInvalid');
        Observer.Expect('737', 'ok 0001-01-03');
        Observer.Expect('738', 'ok 0001-01-03 closing');
        Observer.Expect('1000', 'ok 0001-05-14 closing');
        Observer.Expect('7304849', 'ok 9999-12-31');
        Observer.Expect('7304850', 'ok 9999-12-31 closing');
        Observer.Expect('7304851', 'DateInvalid');
        Observer.Expect('2147483647', 'DateInvalid');
        Observer.Expect('2147483648|text', 'Value was either too large or too small for an Int32.');
        Observer.Expect('2147483648|code', 'AL:Overflow');
        Observer.Expect('3000000000|text', 'Value was either too large or too small for an Int32.');
        Observer.Expect('3000000000|code', 'AL:Overflow');
        Observer.Expect('-1', 'DateInvalid');
        Observer.Expect('-2147483648', 'DateInvalid');
        Observer.Expect('-2147483649|text', 'Value was either too large or too small for an Int32.');
        Observer.Expect('-2147483649|code', 'AL:Overflow');
        Observer.Expect('-3000000000|text', 'Value was either too large or too small for an Int32.');
        Observer.Expect('-3000000000|code', 'AL:Overflow');
        Observer.Verify();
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
    end;

    local procedure Read(Item: Text)
    var
        Value: Date;
    begin
        if TryNum(Value) then
            Observer.Observe(Item, 'ok ' + Describe(Value))
        else
            ObserveRaised(Item);
    end;

    local procedure ReadBig(Item: Text)
    var
        Value: Date;
    begin
        if TryBig(Value) then
            Observer.Observe(Item, 'ok ' + Describe(Value))
        else
            ObserveRaised(Item);
    end;

    // The code alone for the known DateInvalid, to keep a series short; any other error with its text.
    local procedure ObserveRaised(Item: Text)
    begin
        if GetLastErrorCode() = 'DateInvalid' then begin
            Observer.Observe(Item, 'DateInvalid');
            ClearLastError();
        end else
            Observer.ObserveError(Item);
    end;

    [TryFunction]
    local procedure TryNum(var Value: Date)
    begin
        Value := P.Num.AsDate();
    end;

    // The date, and whether BC holds it as a closing date; the check is trapped so that it cannot hide the value.
    local procedure Describe(Value: Date): Text
    var
        Closing: Boolean;
    begin
        if Value = 0D then
            exit('0D');
        if not TryClosing(Value, Closing) then
            exit(Formatted(Value) + ' closing?' + GetLastErrorCode());
        if Closing then
            exit(Formatted(NormalDate(Value)) + ' closing');
        exit(Formatted(Value));
    end;

    local procedure Formatted(Value: Date): Text
    var
        Result: Text;
    begin
        if TryFormat(Value, Result) then
            exit(Result);
        exit('format?' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryFormat(Value: Date; var Result: Text)
    begin
        Result := Format(Value, 0, 9);
    end;

    [TryFunction]
    local procedure TryClosing(Value: Date; var Closing: Boolean)
    begin
        Closing := Value <> NormalDate(Value);
    end;

    [TryFunction]
    local procedure TryBig(var Value: Date)
    begin
        Value := P.BigNum.AsDate();
    end;
}
