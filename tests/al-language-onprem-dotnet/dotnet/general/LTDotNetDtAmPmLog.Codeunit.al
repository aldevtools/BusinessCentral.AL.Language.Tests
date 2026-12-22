// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-call-dotnet-from-al
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; own dotnet aliases LtDs*; reports 99044, 99045; helper 99046, log 99047; codeunit 99043
// Probe: the character before AM/PM in every time text of a DotNet System.DateTime other than ToString() at 12 PM, which DotNetDateTimeKind.al
// (99362) pins (aldevtools/BusinessCentral.AL.Runner#9431). The observed texts spell the character before AM or PM as <U+XXXX> (U+0020 is the
// plain space, U+202F the narrow no-break space) and every other non-ASCII character the same way.
// Moments 12:00 PM, 12:00 AM, 9:05:07 AM, 11:59:59 PM and 1/1/0001 (the value of MinValue), each through ToString without
//   parentheses, ToString('G' / 'g' / 'T' / 't' / 'F' / 'f' / 'h:mm tt'), ToString with CultureInfo('en-US'), ('G', en-US),
//   InvariantCulture, CurrentCulture, GetCultureInfo('en-US'), CultureInfo('en-US', false), ToLongTimeString, ToShortTimeString,
//   String.Format '{0}' and '{0:t}', Convert.ToString, StringBuilder.Append, AL Format(Dn) and DateTimeOffset(Dn).ToString().
//   Also a DotNet Object holding a DateTime, an ArrayList item, Now / UtcNow / CurrentDateTime ToString(), the culture patterns,
//   GlobalLanguage 1033 / 1031 / 2057 / 1036, and two reports: FormatRegion = 'de-DE' and none, each with CurrReport.FormatRegion :=.
// Culture objects with other forms, at 12:00 PM, 12:00 AM and 9:05:07 AM: ToString('g' / 'T' / 't' / 'F' / 'f' / 'h:mm tt',
//   CultureInfo('en-US')), String.Format(CultureInfo('en-US'), '{0}' and '{0:t}', Dn), Convert.ToString(Dn, CultureInfo('en-US')),
//   StringBuilder.AppendFormat(CultureInfo('en-US'), '{0}', Dn), DateTimeOffset.ToString(CultureInfo('en-US')),
//   ToString('T' / 'g', GetCultureInfo('en-US')) and ToString('t', CultureInfo('en-US', false)).
// Measured locally on BC on Linux 27.5, 28.5 and 29.0 (the CI leg setup); all three gave the same values.
//   - The session's .NET CurrentCulture is en-US with LongTimePattern "h:mm:ss tt" and ShortTimePattern "h:mm tt" with a PLAIN space
//     (U+0020). Every form that uses the current culture writes U+0020 before AM/PM: every ToString format listed above, ToLongTimeString,
//     ToShortTimeString, String.Format, Convert.ToString, StringBuilder.Append, DateTimeOffset.ToString(), a DotNet Object, Now.
//   - A culture object made in code writes U+202F (narrow no-break space): CultureInfo('en-US'), CultureInfo('en-US', false) and
//     GetCultureInfo('en-US'); their patterns are "h:mm:ss<U+202F>tt". InvariantCulture writes 24-hour time without AM/PM.
//     The measured forms with such a culture object write U+202F too: CultureInfo('en-US') with no specifier, 'G', 'g', 'T', 't', 'F',
//     'f', String.Format ('{0}' and '{0:t}'), Convert.ToString, StringBuilder.AppendFormat and DateTimeOffset.ToString;
//     GetCultureInfo('en-US') with no specifier, 'T' and 'g'; CultureInfo('en-US', false) with no specifier and 't'. The custom format
//     'h:mm tt' writes the space of the format string (U+0020) with the current culture and with CultureInfo('en-US').
//   - GlobalLanguage does not change the .NET culture (still en-US for 1031, 2057, 1036).
//   - In a report with FormatRegion = 'de-DE' the .NET culture is de-DE (24-hour, no AM/PM) in OnPreReport and OnAfterGetRecord;
//     CurrReport.FormatRegion := 'en-GB' switches it to en-GB in that trigger only (OnAfterGetRecord is back to de-DE, while AL Format
//     keeps en-GB). A report without the property is en-US; := 'de-DE' switches the .NET culture in that trigger only. After the
//     reports the session is en-US again.
//   - AL Format(Dn) gives the AL DateTime format ("01/15/23 12:00 PM"), and an empty text for 1/1/0001.
// Possible Linux suspect: every cell that depends on culture data, both the U+0020 session-culture cells and the U+202F culture-object
//   cells. On the same host the culture object en-US has "h:mm:ss<U+202F>tt" while CurrentCulture has "h:mm:ss tt", so BC or the Linux
//   image sets up the session culture, and this probe does not show which. The Windows nightly does not run the OnPrem DotNet app yet,
//   so no Windows run has checked these cells.
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.DateTime"; LtDsDateTime) { }
        type("System.DateTimeOffset"; LtDsOffset) { }
        type("System.String"; LtDsString) { }
        type("System.Convert"; LtDsConvert) { }
        type("System.Text.StringBuilder"; LtDsBuilder) { }
        type("System.Globalization.CultureInfo"; LtDsCulture) { }
        type("System.Collections.ArrayList"; LtDsList) { }
        type("System.Object"; LtDsObject) { }
    }
}

// Logs the DotNet texts of 2023-01-15 15:00 UTC from inside a report with the FormatRegion property: in OnPreReport before and after
// CurrReport.FormatRegion := 'en-GB', and in OnAfterGetRecord of its one row.
report 99044 "LT DotNet DtRegion De"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.Add('row: ' + Txt.Texts());
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('property: ' + Txt.Texts());
        CurrReport.FormatRegion := 'en-GB';
        Log.Add('after en-GB: ' + Txt.Texts());
    end;

    var
        Txt: Codeunit "LT DotNet DtAmPmText";
        Log: Codeunit "LT DotNet DtAmPmLog";
}

// The same without the property, before and after CurrReport.FormatRegion := 'de-DE'.
report 99045 "LT DotNet DtRegion None"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.Add('row: ' + Txt.Texts());
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('none: ' + Txt.Texts());
        CurrReport.FormatRegion := 'de-DE';
        Log.Add('after de-DE: ' + Txt.Texts());
    end;

    var
        Txt: Codeunit "LT DotNet DtAmPmText";
        Log: Codeunit "LT DotNet DtAmPmLog";
}

// The texts the two reports wrote (used by codeunit 99043 only).
codeunit 99047 "LT DotNet DtAmPmLog"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' | ';
        Lines += Line;
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := Lines;
        Lines := '';
        exit(R);
    end;
}

// Shared helpers (not a test codeunit).
codeunit 99046 "LT DotNet DtAmPmText"
{
    // The text with the character before AM / PM written as <U+XXXX>, and every other character above U+007E written the same way.
    procedure Spell(S: Text): Text
    var
        i: Integer;
        Code: Integer;
        Result: Text;
        Next2: Text;
    begin
        for i := 1 to StrLen(S) do begin
            Code := S[i];
            Next2 := CopyStr(S, i + 1, 2);
            if (Code > 126) or ((Code = 32) and (Next2 in ['AM', 'PM'])) then
                Result += '<U+' + Hex4(Code) + '>'
            else
                Result += CopyStr(S, i, 1);
        end;
        exit(Result);
    end;

    procedure Hex4(Code: Integer): Text
    var
        Hex: Text;
    begin
        Hex := '0123456789ABCDEF';
        exit(CopyStr(Hex, (Code div 4096) + 1, 1) + CopyStr(Hex, ((Code div 256) mod 16) + 1, 1) + CopyStr(Hex, ((Code div 16) mod 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1));
    end;

    // The character just before the last 'AM' or 'PM' of S, as U+XXXX, or 'no AM/PM'.
    procedure SepBeforeAmPm(S: Text): Text
    var
        L: Integer;
        Tail: Text;
        Code: Integer;
    begin
        L := StrLen(S);
        if L < 3 then
            exit('no AM/PM');
        Tail := CopyStr(S, L - 1, 2);
        if not (Tail in ['AM', 'PM']) then
            exit('no AM/PM');
        Code := S[L - 2];
        exit('U+' + Hex4(Code));
    end;

    // The current .NET culture, ToString(), ToString('t') and the AL Format of 2023-01-15 15:00 UTC.
    procedure Texts(): Text
    var
        Dn: DotNet LtDsDateTime;
        Culture: DotNet LtDsCulture;
        Al: DateTime;
    begin
        Evaluate(Al, '2023-01-15T15:00:00Z', 9);
        Dn := Al;
        exit('culture=' + Culture.CurrentCulture.Name + ' tostring=' + Spell(Dn.ToString()) + ' t=' + Spell(Dn.ToString('t')) + ' al=' + Spell(Format(Al)));
    end;
}

codeunit 99043 "LT DotNet DtAmPmSpace"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Txt: Codeunit "LT DotNet DtAmPmText";

    local procedure Utc(Moment: Text): DateTime
    var
        Dt: DateTime;
    begin
        Evaluate(Dt, Moment, 9);
        exit(Dt);
    end;

    local procedure Make(Moment: Text; var Dn: DotNet LtDsDateTime)
    begin
        if Moment = 'minvalue' then
            Dn := Dn.DateTime(1, 1, 1, 0, 0, 0) // the value of DateTime.MinValue (AL does not reach the static field)
        else
            Dn := Utc(Moment);
    end;

    [TryFunction]
    local procedure DoForm(Moment: Text; Form: Text; var R: Text)
    var
        Dn: DotNet LtDsDateTime;
        Off: DotNet LtDsOffset;
        Str: DotNet LtDsString;
        Conv: DotNet LtDsConvert;
        Sb: DotNet LtDsBuilder;
        Culture: DotNet LtDsCulture;
    begin
        Make(Moment, Dn);
        case Form of
            'tostring':
                R := Dn.ToString();
            'tostring-noparens':
                R := Dn.ToString;
            'tostring-G':
                R := Dn.ToString('G');
            'tostring-g':
                R := Dn.ToString('g');
            'tostring-T':
                R := Dn.ToString('T');
            'tostring-t':
                R := Dn.ToString('t');
            'tostring-F':
                R := Dn.ToString('F');
            'tostring-f':
                R := Dn.ToString('f');
            'tostring-h:mm tt':
                R := Dn.ToString('h:mm tt');
            'tostring-en-US':
                R := Dn.ToString(Culture.CultureInfo('en-US'));
            'tostring-G-en-US':
                R := Dn.ToString('G', Culture.CultureInfo('en-US'));
            'tostring-invariant':
                R := Dn.ToString(Culture.InvariantCulture);
            'tostring-currentculture':
                R := Dn.ToString(Culture.CurrentCulture);
            'tostring-getcultureinfo-en-US':
                R := Dn.ToString(Culture.GetCultureInfo('en-US'));
            'tostring-en-US-nouseroverride':
                R := Dn.ToString(Culture.CultureInfo('en-US', false));
            'tolongtimestring':
                R := Dn.ToLongTimeString();
            'toshorttimestring':
                R := Dn.ToShortTimeString();
            'string-format':
                R := Str.Format('{0}', Dn);
            'string-format-t':
                R := Str.Format('{0:t}', Dn);
            'convert-tostring':
                R := Conv.ToString(Dn);
            'stringbuilder-append':
                begin
                    Sb := Sb.StringBuilder();
                    Sb.Append(Dn);
                    R := Sb.ToString();
                end;
            'al-format':
                R := Format(Dn);
            'datetimeoffset-tostring':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString();
                end;
            // Culture objects made in code with other format specifiers and other members.
            'tostring-g-en-US':
                R := Dn.ToString('g', Culture.CultureInfo('en-US'));
            'tostring-T-en-US':
                R := Dn.ToString('T', Culture.CultureInfo('en-US'));
            'tostring-t-en-US':
                R := Dn.ToString('t', Culture.CultureInfo('en-US'));
            'tostring-F-en-US':
                R := Dn.ToString('F', Culture.CultureInfo('en-US'));
            'tostring-f-en-US':
                R := Dn.ToString('f', Culture.CultureInfo('en-US'));
            'tostring-h:mm tt-en-US':
                R := Dn.ToString('h:mm tt', Culture.CultureInfo('en-US'));
            'string-format-en-US':
                R := Str.Format(Culture.CultureInfo('en-US'), '{0}', Dn);
            'string-format-t-en-US':
                R := Str.Format(Culture.CultureInfo('en-US'), '{0:t}', Dn);
            'convert-tostring-en-US':
                R := Conv.ToString(Dn, Culture.CultureInfo('en-US'));
            'stringbuilder-appendformat-en-US':
                begin
                    Sb := Sb.StringBuilder();
                    Sb.AppendFormat(Culture.CultureInfo('en-US'), '{0}', Dn);
                    R := Sb.ToString();
                end;
            'datetimeoffset-tostring-en-US':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString(Culture.CultureInfo('en-US'));
                end;
            'tostring-T-getcultureinfo-en-US':
                R := Dn.ToString('T', Culture.GetCultureInfo('en-US'));
            'tostring-g-getcultureinfo-en-US':
                R := Dn.ToString('g', Culture.GetCultureInfo('en-US'));
            'tostring-t-en-US-nouseroverride':
                R := Dn.ToString('t', Culture.CultureInfo('en-US', false));
        end;
    end;

    local procedure Run(Moment: Text; Form: Text): Text
    var
        R: Text;
    begin
        ClearLastError();
        if DoForm(Moment, Form, R) then
            exit('ok:' + Txt.Spell(R));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ObserveMoment(Moment: Text; WithToString: Boolean; var Obs: Codeunit "Probe Observer")
    begin
        if WithToString then
            Obs.Observe('tostring', Run(Moment, 'tostring'));
        Obs.Observe('tostring-noparens', Run(Moment, 'tostring-noparens'));
        Obs.Observe('tostring-G', Run(Moment, 'tostring-G'));
        Obs.Observe('tostring-g', Run(Moment, 'tostring-g'));
        Obs.Observe('tostring-T', Run(Moment, 'tostring-T'));
        Obs.Observe('tostring-t', Run(Moment, 'tostring-t'));
        Obs.Observe('tostring-F', Run(Moment, 'tostring-F'));
        Obs.Observe('tostring-f', Run(Moment, 'tostring-f'));
        Obs.Observe('tostring-h:mm tt', Run(Moment, 'tostring-h:mm tt'));
        Obs.Observe('tostring-en-US', Run(Moment, 'tostring-en-US'));
        Obs.Observe('tostring-G-en-US', Run(Moment, 'tostring-G-en-US'));
        Obs.Observe('tostring-invariant', Run(Moment, 'tostring-invariant'));
        Obs.Observe('tostring-currentculture', Run(Moment, 'tostring-currentculture'));
        Obs.Observe('tostring-getcultureinfo-en-US', Run(Moment, 'tostring-getcultureinfo-en-US'));
        Obs.Observe('tostring-en-US-nouseroverride', Run(Moment, 'tostring-en-US-nouseroverride'));
        Obs.Observe('tolongtimestring', Run(Moment, 'tolongtimestring'));
        Obs.Observe('toshorttimestring', Run(Moment, 'toshorttimestring'));
        Obs.Observe('string-format', Run(Moment, 'string-format'));
        Obs.Observe('string-format-t', Run(Moment, 'string-format-t'));
        Obs.Observe('convert-tostring', Run(Moment, 'convert-tostring'));
        Obs.Observe('stringbuilder-append', Run(Moment, 'stringbuilder-append'));
        Obs.Observe('al-format', Run(Moment, 'al-format'));
        Obs.Observe('datetimeoffset-tostring', Run(Moment, 'datetimeoffset-tostring'));
    end;

    local procedure ObserveCultureForms(Moment: Text; var Obs: Codeunit "Probe Observer")
    begin
        Obs.Observe('tostring-g-en-US', Run(Moment, 'tostring-g-en-US'));
        Obs.Observe('tostring-T-en-US', Run(Moment, 'tostring-T-en-US'));
        Obs.Observe('tostring-t-en-US', Run(Moment, 'tostring-t-en-US'));
        Obs.Observe('tostring-F-en-US', Run(Moment, 'tostring-F-en-US'));
        Obs.Observe('tostring-f-en-US', Run(Moment, 'tostring-f-en-US'));
        Obs.Observe('tostring-h:mm tt-en-US', Run(Moment, 'tostring-h:mm tt-en-US'));
        Obs.Observe('string-format-en-US', Run(Moment, 'string-format-en-US'));
        Obs.Observe('string-format-t-en-US', Run(Moment, 'string-format-t-en-US'));
        Obs.Observe('convert-tostring-en-US', Run(Moment, 'convert-tostring-en-US'));
        Obs.Observe('stringbuilder-appendformat-en-US', Run(Moment, 'stringbuilder-appendformat-en-US'));
        Obs.Observe('datetimeoffset-tostring-en-US', Run(Moment, 'datetimeoffset-tostring-en-US'));
        Obs.Observe('tostring-T-getcultureinfo-en-US', Run(Moment, 'tostring-T-getcultureinfo-en-US'));
        Obs.Observe('tostring-g-getcultureinfo-en-US', Run(Moment, 'tostring-g-getcultureinfo-en-US'));
        Obs.Observe('tostring-t-en-US-nouseroverride', Run(Moment, 'tostring-t-en-US-nouseroverride'));
    end;

    [Test]
    procedure AmPm_Noon_EveryForm()
    var
        Obs: Codeunit "Probe Observer";
    begin
        // ToString() at this moment is pinned by DotNetDateTimeKind.al.
        ObserveMoment('2023-01-15T12:00:00Z', false, Obs);
        Obs.Expect('tostring-noparens', 'ok:1/15/2023 12:00:00<U+0020>PM');
        Obs.Expect('tostring-G', 'ok:1/15/2023 12:00:00<U+0020>PM');
        Obs.Expect('tostring-g', 'ok:1/15/2023 12:00<U+0020>PM');
        Obs.Expect('tostring-T', 'ok:12:00:00<U+0020>PM');
        Obs.Expect('tostring-t', 'ok:12:00<U+0020>PM');
        Obs.Expect('tostring-F', 'ok:Sunday, January 15, 2023 12:00:00<U+0020>PM');
        Obs.Expect('tostring-f', 'ok:Sunday, January 15, 2023 12:00<U+0020>PM');
        Obs.Expect('tostring-h:mm tt', 'ok:12:00<U+0020>PM');
        Obs.Expect('tostring-en-US', 'ok:1/15/2023 12:00:00<U+202F>PM');
        Obs.Expect('tostring-G-en-US', 'ok:1/15/2023 12:00:00<U+202F>PM');
        Obs.Expect('tostring-invariant', 'ok:01/15/2023 12:00:00');
        Obs.Expect('tostring-currentculture', 'ok:1/15/2023 12:00:00<U+0020>PM');
        Obs.Expect('tostring-getcultureinfo-en-US', 'ok:1/15/2023 12:00:00<U+202F>PM');
        Obs.Expect('tostring-en-US-nouseroverride', 'ok:1/15/2023 12:00:00<U+202F>PM');
        Obs.Expect('tolongtimestring', 'ok:12:00:00<U+0020>PM');
        Obs.Expect('toshorttimestring', 'ok:12:00<U+0020>PM');
        Obs.Expect('string-format', 'ok:1/15/2023 12:00:00<U+0020>PM');
        Obs.Expect('string-format-t', 'ok:12:00<U+0020>PM');
        Obs.Expect('convert-tostring', 'ok:1/15/2023 12:00:00<U+0020>PM');
        Obs.Expect('stringbuilder-append', 'ok:1/15/2023 12:00:00<U+0020>PM');
        Obs.Expect('al-format', 'ok:01/15/23 12:00<U+0020>PM');
        Obs.Expect('datetimeoffset-tostring', 'ok:1/15/2023 12:00:00<U+0020>PM +00:00');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_Midnight_EveryForm()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T00:00:00Z', true, Obs);
        Obs.Expect('tostring', 'ok:1/15/2023 12:00:00<U+0020>AM');
        Obs.Expect('tostring-noparens', 'ok:1/15/2023 12:00:00<U+0020>AM');
        Obs.Expect('tostring-G', 'ok:1/15/2023 12:00:00<U+0020>AM');
        Obs.Expect('tostring-g', 'ok:1/15/2023 12:00<U+0020>AM');
        Obs.Expect('tostring-T', 'ok:12:00:00<U+0020>AM');
        Obs.Expect('tostring-t', 'ok:12:00<U+0020>AM');
        Obs.Expect('tostring-F', 'ok:Sunday, January 15, 2023 12:00:00<U+0020>AM');
        Obs.Expect('tostring-f', 'ok:Sunday, January 15, 2023 12:00<U+0020>AM');
        Obs.Expect('tostring-h:mm tt', 'ok:12:00<U+0020>AM');
        Obs.Expect('tostring-en-US', 'ok:1/15/2023 12:00:00<U+202F>AM');
        Obs.Expect('tostring-G-en-US', 'ok:1/15/2023 12:00:00<U+202F>AM');
        Obs.Expect('tostring-invariant', 'ok:01/15/2023 00:00:00');
        Obs.Expect('tostring-currentculture', 'ok:1/15/2023 12:00:00<U+0020>AM');
        Obs.Expect('tostring-getcultureinfo-en-US', 'ok:1/15/2023 12:00:00<U+202F>AM');
        Obs.Expect('tostring-en-US-nouseroverride', 'ok:1/15/2023 12:00:00<U+202F>AM');
        Obs.Expect('tolongtimestring', 'ok:12:00:00<U+0020>AM');
        Obs.Expect('toshorttimestring', 'ok:12:00<U+0020>AM');
        Obs.Expect('string-format', 'ok:1/15/2023 12:00:00<U+0020>AM');
        Obs.Expect('string-format-t', 'ok:12:00<U+0020>AM');
        Obs.Expect('convert-tostring', 'ok:1/15/2023 12:00:00<U+0020>AM');
        Obs.Expect('stringbuilder-append', 'ok:1/15/2023 12:00:00<U+0020>AM');
        Obs.Expect('al-format', 'ok:01/15/23 12:00<U+0020>AM');
        Obs.Expect('datetimeoffset-tostring', 'ok:1/15/2023 12:00:00<U+0020>AM +00:00');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_OneDigitAmHour_EveryForm()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T09:05:07Z', true, Obs);
        Obs.Expect('tostring', 'ok:1/15/2023 9:05:07<U+0020>AM');
        Obs.Expect('tostring-noparens', 'ok:1/15/2023 9:05:07<U+0020>AM');
        Obs.Expect('tostring-G', 'ok:1/15/2023 9:05:07<U+0020>AM');
        Obs.Expect('tostring-g', 'ok:1/15/2023 9:05<U+0020>AM');
        Obs.Expect('tostring-T', 'ok:9:05:07<U+0020>AM');
        Obs.Expect('tostring-t', 'ok:9:05<U+0020>AM');
        Obs.Expect('tostring-F', 'ok:Sunday, January 15, 2023 9:05:07<U+0020>AM');
        Obs.Expect('tostring-f', 'ok:Sunday, January 15, 2023 9:05<U+0020>AM');
        Obs.Expect('tostring-h:mm tt', 'ok:9:05<U+0020>AM');
        Obs.Expect('tostring-en-US', 'ok:1/15/2023 9:05:07<U+202F>AM');
        Obs.Expect('tostring-G-en-US', 'ok:1/15/2023 9:05:07<U+202F>AM');
        Obs.Expect('tostring-invariant', 'ok:01/15/2023 09:05:07');
        Obs.Expect('tostring-currentculture', 'ok:1/15/2023 9:05:07<U+0020>AM');
        Obs.Expect('tostring-getcultureinfo-en-US', 'ok:1/15/2023 9:05:07<U+202F>AM');
        Obs.Expect('tostring-en-US-nouseroverride', 'ok:1/15/2023 9:05:07<U+202F>AM');
        Obs.Expect('tolongtimestring', 'ok:9:05:07<U+0020>AM');
        Obs.Expect('toshorttimestring', 'ok:9:05<U+0020>AM');
        Obs.Expect('string-format', 'ok:1/15/2023 9:05:07<U+0020>AM');
        Obs.Expect('string-format-t', 'ok:9:05<U+0020>AM');
        Obs.Expect('convert-tostring', 'ok:1/15/2023 9:05:07<U+0020>AM');
        Obs.Expect('stringbuilder-append', 'ok:1/15/2023 9:05:07<U+0020>AM');
        Obs.Expect('al-format', 'ok:01/15/23 09:05<U+0020>AM');
        Obs.Expect('datetimeoffset-tostring', 'ok:1/15/2023 9:05:07<U+0020>AM +00:00');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_LastSecondPm_EveryForm()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T23:59:59Z', true, Obs);
        Obs.Expect('tostring', 'ok:1/15/2023 11:59:59<U+0020>PM');
        Obs.Expect('tostring-noparens', 'ok:1/15/2023 11:59:59<U+0020>PM');
        Obs.Expect('tostring-G', 'ok:1/15/2023 11:59:59<U+0020>PM');
        Obs.Expect('tostring-g', 'ok:1/15/2023 11:59<U+0020>PM');
        Obs.Expect('tostring-T', 'ok:11:59:59<U+0020>PM');
        Obs.Expect('tostring-t', 'ok:11:59<U+0020>PM');
        Obs.Expect('tostring-F', 'ok:Sunday, January 15, 2023 11:59:59<U+0020>PM');
        Obs.Expect('tostring-f', 'ok:Sunday, January 15, 2023 11:59<U+0020>PM');
        Obs.Expect('tostring-h:mm tt', 'ok:11:59<U+0020>PM');
        Obs.Expect('tostring-en-US', 'ok:1/15/2023 11:59:59<U+202F>PM');
        Obs.Expect('tostring-G-en-US', 'ok:1/15/2023 11:59:59<U+202F>PM');
        Obs.Expect('tostring-invariant', 'ok:01/15/2023 23:59:59');
        Obs.Expect('tostring-currentculture', 'ok:1/15/2023 11:59:59<U+0020>PM');
        Obs.Expect('tostring-getcultureinfo-en-US', 'ok:1/15/2023 11:59:59<U+202F>PM');
        Obs.Expect('tostring-en-US-nouseroverride', 'ok:1/15/2023 11:59:59<U+202F>PM');
        Obs.Expect('tolongtimestring', 'ok:11:59:59<U+0020>PM');
        Obs.Expect('toshorttimestring', 'ok:11:59<U+0020>PM');
        Obs.Expect('string-format', 'ok:1/15/2023 11:59:59<U+0020>PM');
        Obs.Expect('string-format-t', 'ok:11:59<U+0020>PM');
        Obs.Expect('convert-tostring', 'ok:1/15/2023 11:59:59<U+0020>PM');
        Obs.Expect('stringbuilder-append', 'ok:1/15/2023 11:59:59<U+0020>PM');
        Obs.Expect('al-format', 'ok:01/15/23 11:59<U+0020>PM');
        Obs.Expect('datetimeoffset-tostring', 'ok:1/15/2023 11:59:59<U+0020>PM +00:00');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_MinValue_EveryForm()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('minvalue', true, Obs);
        Obs.Expect('tostring', 'ok:1/1/0001 12:00:00<U+0020>AM');
        Obs.Expect('tostring-noparens', 'ok:1/1/0001 12:00:00<U+0020>AM');
        Obs.Expect('tostring-G', 'ok:1/1/0001 12:00:00<U+0020>AM');
        Obs.Expect('tostring-g', 'ok:1/1/0001 12:00<U+0020>AM');
        Obs.Expect('tostring-T', 'ok:12:00:00<U+0020>AM');
        Obs.Expect('tostring-t', 'ok:12:00<U+0020>AM');
        Obs.Expect('tostring-F', 'ok:Monday, January 1, 0001 12:00:00<U+0020>AM');
        Obs.Expect('tostring-f', 'ok:Monday, January 1, 0001 12:00<U+0020>AM');
        Obs.Expect('tostring-h:mm tt', 'ok:12:00<U+0020>AM');
        Obs.Expect('tostring-en-US', 'ok:1/1/0001 12:00:00<U+202F>AM');
        Obs.Expect('tostring-G-en-US', 'ok:1/1/0001 12:00:00<U+202F>AM');
        Obs.Expect('tostring-invariant', 'ok:01/01/0001 00:00:00');
        Obs.Expect('tostring-currentculture', 'ok:1/1/0001 12:00:00<U+0020>AM');
        Obs.Expect('tostring-getcultureinfo-en-US', 'ok:1/1/0001 12:00:00<U+202F>AM');
        Obs.Expect('tostring-en-US-nouseroverride', 'ok:1/1/0001 12:00:00<U+202F>AM');
        Obs.Expect('tolongtimestring', 'ok:12:00:00<U+0020>AM');
        Obs.Expect('toshorttimestring', 'ok:12:00<U+0020>AM');
        Obs.Expect('string-format', 'ok:1/1/0001 12:00:00<U+0020>AM');
        Obs.Expect('string-format-t', 'ok:12:00<U+0020>AM');
        Obs.Expect('convert-tostring', 'ok:1/1/0001 12:00:00<U+0020>AM');
        Obs.Expect('stringbuilder-append', 'ok:1/1/0001 12:00:00<U+0020>AM');
        Obs.Expect('al-format', 'ok:');
        Obs.Expect('datetimeoffset-tostring', 'ok:1/1/0001 12:00:00<U+0020>AM +00:00');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_ObjectNowAndCulture()
    var
        Obs: Codeunit "Probe Observer";
        Dn: DotNet LtDsDateTime;
        Obj: DotNet LtDsObject;
        List: DotNet LtDsList;
        Culture: DotNet LtDsCulture;
    begin
        Dn := Utc('2023-01-15T15:00:00Z');
        Obj := Dn;
        Obs.Observe('object_tostring', Txt.Spell(Obj.ToString()));
        List := List.ArrayList();
        List.Add(Dn);
        Obj := List.Item(0);
        Obs.Observe('arraylist_item_tostring', Txt.Spell(Obj.ToString()));
        Obs.Observe('arraylist_item_al_format', Txt.Spell(Format(List.Item(0))));
        Dn := Dn.Now;
        Obs.Observe('now_tostring_sep', Txt.SepBeforeAmPm(Dn.ToString()));
        Dn := Dn.UtcNow;
        Obs.Observe('utcnow_tostring_sep', Txt.SepBeforeAmPm(Dn.ToString()));
        Dn := CurrentDateTime();
        Obs.Observe('currentdatetime_tostring_sep', Txt.SepBeforeAmPm(Dn.ToString()));
        Obs.Observe('current_culture', Culture.CurrentCulture.Name);
        Obs.Observe('current_ui_culture', Culture.CurrentUICulture.Name);
        Obs.Observe('current_longtimepattern', Txt.Spell(Culture.CurrentCulture.DateTimeFormat.LongTimePattern));
        Obs.Observe('current_shorttimepattern', Txt.Spell(Culture.CurrentCulture.DateTimeFormat.ShortTimePattern));
        Obs.Observe('current_pmdesignator', Txt.Spell(Culture.CurrentCulture.DateTimeFormat.PMDesignator));
        Obs.Observe('en-US_longtimepattern', Txt.Spell(Culture.CultureInfo('en-US').DateTimeFormat.LongTimePattern));
        Obs.Observe('en-US_shorttimepattern', Txt.Spell(Culture.CultureInfo('en-US').DateTimeFormat.ShortTimePattern));
        Obs.Observe('invariant_longtimepattern', Txt.Spell(Culture.InvariantCulture.DateTimeFormat.LongTimePattern));
        Obs.Observe('al_format_3pm', Txt.Spell(Format(Utc('2023-01-15T15:00:00Z'))));
        Obs.Expect('object_tostring', '1/15/2023 3:00:00<U+0020>PM');
        Obs.Expect('arraylist_item_tostring', '1/15/2023 3:00:00<U+0020>PM');
        Obs.Expect('arraylist_item_al_format', '01/15/23 03:00<U+0020>PM');
        Obs.Expect('now_tostring_sep', 'U+0020');
        Obs.Expect('utcnow_tostring_sep', 'U+0020');
        Obs.Expect('currentdatetime_tostring_sep', 'U+0020');
        Obs.Expect('current_culture', 'en-US');
        Obs.Expect('current_ui_culture', 'en-US');
        Obs.Expect('current_longtimepattern', 'h:mm:ss tt');
        Obs.Expect('current_shorttimepattern', 'h:mm tt');
        Obs.Expect('current_pmdesignator', 'PM');
        Obs.Expect('en-US_longtimepattern', 'h:mm:ss<U+202F>tt');
        Obs.Expect('en-US_shorttimepattern', 'h:mm<U+202F>tt');
        Obs.Expect('invariant_longtimepattern', 'HH:mm:ss');
        Obs.Expect('al_format_3pm', '01/15/23 03:00<U+0020>PM');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure TrySetLanguage(Language: Integer)
    begin
        GlobalLanguage(Language);
    end;

    local procedure UnderLanguage(Language: Integer): Text
    var
        Saved: Integer;
        R: Text;
    begin
        Saved := GlobalLanguage();
        ClearLastError();
        if TrySetLanguage(Language) then
            R := 'lang=' + Format(GlobalLanguage()) + ' ' + Txt.Texts()
        else
            R := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
        GlobalLanguage(Saved);
        exit(R);
    end;

    [Test]
    procedure AmPm_GlobalLanguage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Obs.Observe('default', 'lang=' + Format(GlobalLanguage()) + ' ' + Txt.Texts());
        Obs.Observe('globallanguage_1033', UnderLanguage(1033));
        Obs.Observe('globallanguage_1031', UnderLanguage(1031));
        Obs.Observe('globallanguage_2057', UnderLanguage(2057));
        Obs.Observe('globallanguage_1036', UnderLanguage(1036));
        Obs.Observe('restored', 'lang=' + Format(GlobalLanguage()) + ' ' + Txt.Texts());
        Obs.Expect('default', 'lang=1033 culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM');
        Obs.Expect('globallanguage_1033', 'lang=1033 culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM');
        Obs.Expect('globallanguage_1031', 'lang=1031 culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM');
        Obs.Expect('globallanguage_2057', 'lang=2057 culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM');
        Obs.Expect('globallanguage_1036', 'lang=1036 culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM');
        Obs.Expect('restored', 'lang=1033 culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_ReportFormatRegion()
    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "LT DotNet DtAmPmLog";
    begin
        Log.Take();
        Report.Run(Report::"LT DotNet DtRegion De", false);
        Obs.Observe('report_formatregion_de-DE', Log.Take());
        Report.Run(Report::"LT DotNet DtRegion None", false);
        Obs.Observe('report_no_formatregion', Log.Take());
        Obs.Observe('after_reports', Txt.Texts());
        Obs.Expect('report_formatregion_de-DE', 'property: culture=de-DE tostring=15.01.2023 15:00:00 t=15:00 al=15.01.23 15:00 | after en-GB: culture=en-GB tostring=15/01/2023 15:00:00 t=15:00 al=15/01/23 15:00 | row: culture=de-DE tostring=15.01.2023 15:00:00 t=15:00 al=15/01/23 15:00');
        Obs.Expect('report_no_formatregion', 'none: culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM | after de-DE: culture=de-DE tostring=15.01.2023 15:00:00 t=15:00 al=15.01.23 15:00 | row: culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=15.01.23 15:00');
        Obs.Expect('after_reports', 'culture=en-US tostring=1/15/2023 3:00:00<U+0020>PM t=3:00<U+0020>PM al=01/15/23 03:00<U+0020>PM');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_Noon_CultureObjectForms()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveCultureForms('2023-01-15T12:00:00Z', Obs);
        Obs.Expect('tostring-g-en-US', 'ok:1/15/2023 12:00<U+202F>PM');
        Obs.Expect('tostring-T-en-US', 'ok:12:00:00<U+202F>PM');
        Obs.Expect('tostring-t-en-US', 'ok:12:00<U+202F>PM');
        Obs.Expect('tostring-F-en-US', 'ok:Sunday, January 15, 2023 12:00:00<U+202F>PM');
        Obs.Expect('tostring-f-en-US', 'ok:Sunday, January 15, 2023 12:00<U+202F>PM');
        Obs.Expect('tostring-h:mm tt-en-US', 'ok:12:00<U+0020>PM');
        Obs.Expect('string-format-en-US', 'ok:1/15/2023 12:00:00<U+202F>PM');
        Obs.Expect('string-format-t-en-US', 'ok:12:00<U+202F>PM');
        Obs.Expect('convert-tostring-en-US', 'ok:1/15/2023 12:00:00<U+202F>PM');
        Obs.Expect('stringbuilder-appendformat-en-US', 'ok:1/15/2023 12:00:00<U+202F>PM');
        Obs.Expect('datetimeoffset-tostring-en-US', 'ok:1/15/2023 12:00:00<U+202F>PM +00:00');
        Obs.Expect('tostring-T-getcultureinfo-en-US', 'ok:12:00:00<U+202F>PM');
        Obs.Expect('tostring-g-getcultureinfo-en-US', 'ok:1/15/2023 12:00<U+202F>PM');
        Obs.Expect('tostring-t-en-US-nouseroverride', 'ok:12:00<U+202F>PM');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_Midnight_CultureObjectForms()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveCultureForms('2023-01-15T00:00:00Z', Obs);
        Obs.Expect('tostring-g-en-US', 'ok:1/15/2023 12:00<U+202F>AM');
        Obs.Expect('tostring-T-en-US', 'ok:12:00:00<U+202F>AM');
        Obs.Expect('tostring-t-en-US', 'ok:12:00<U+202F>AM');
        Obs.Expect('tostring-F-en-US', 'ok:Sunday, January 15, 2023 12:00:00<U+202F>AM');
        Obs.Expect('tostring-f-en-US', 'ok:Sunday, January 15, 2023 12:00<U+202F>AM');
        Obs.Expect('tostring-h:mm tt-en-US', 'ok:12:00<U+0020>AM');
        Obs.Expect('string-format-en-US', 'ok:1/15/2023 12:00:00<U+202F>AM');
        Obs.Expect('string-format-t-en-US', 'ok:12:00<U+202F>AM');
        Obs.Expect('convert-tostring-en-US', 'ok:1/15/2023 12:00:00<U+202F>AM');
        Obs.Expect('stringbuilder-appendformat-en-US', 'ok:1/15/2023 12:00:00<U+202F>AM');
        Obs.Expect('datetimeoffset-tostring-en-US', 'ok:1/15/2023 12:00:00<U+202F>AM +00:00');
        Obs.Expect('tostring-T-getcultureinfo-en-US', 'ok:12:00:00<U+202F>AM');
        Obs.Expect('tostring-g-getcultureinfo-en-US', 'ok:1/15/2023 12:00<U+202F>AM');
        Obs.Expect('tostring-t-en-US-nouseroverride', 'ok:12:00<U+202F>AM');
        Obs.Verify();
    end;

    [Test]
    procedure AmPm_OneDigitAmHour_CultureObjectForms()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveCultureForms('2023-01-15T09:05:07Z', Obs);
        Obs.Expect('tostring-g-en-US', 'ok:1/15/2023 9:05<U+202F>AM');
        Obs.Expect('tostring-T-en-US', 'ok:9:05:07<U+202F>AM');
        Obs.Expect('tostring-t-en-US', 'ok:9:05<U+202F>AM');
        Obs.Expect('tostring-F-en-US', 'ok:Sunday, January 15, 2023 9:05:07<U+202F>AM');
        Obs.Expect('tostring-f-en-US', 'ok:Sunday, January 15, 2023 9:05<U+202F>AM');
        Obs.Expect('tostring-h:mm tt-en-US', 'ok:9:05<U+0020>AM');
        Obs.Expect('string-format-en-US', 'ok:1/15/2023 9:05:07<U+202F>AM');
        Obs.Expect('string-format-t-en-US', 'ok:9:05<U+202F>AM');
        Obs.Expect('convert-tostring-en-US', 'ok:1/15/2023 9:05:07<U+202F>AM');
        Obs.Expect('stringbuilder-appendformat-en-US', 'ok:1/15/2023 9:05:07<U+202F>AM');
        Obs.Expect('datetimeoffset-tostring-en-US', 'ok:1/15/2023 9:05:07<U+202F>AM +00:00');
        Obs.Expect('tostring-T-getcultureinfo-en-US', 'ok:9:05:07<U+202F>AM');
        Obs.Expect('tostring-g-getcultureinfo-en-US', 'ok:1/15/2023 9:05<U+202F>AM');
        Obs.Expect('tostring-t-en-US-nouseroverride', 'ok:9:05<U+202F>AM');
        Obs.Verify();
    end;
}
