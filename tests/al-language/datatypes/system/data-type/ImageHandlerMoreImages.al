// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: System Application "Base64 Convert", "Temp Blob"
// Probe (al-runner issue 10021, round 1 of the runner review): more inputs for the Image Handler Management probes as base64 text:
// TIFF (little-endian, big-endian, LZW, header only), ICO (BMP entry, PNG entry, header only), WebP (lossy, lossy with alpha, lossless,
// header only), JPEG, BMP and GIF files cut at their headers, top-down and OS/2 BMP, a GIF whose screen differs from its image, a
// single-line SVG and plain PBM, PGM text. Not a test codeunit. Object id 74950.

using System.Utilities;
using System.Text;

codeunit 74950 "LT IH More Images"
{
    procedure Load(Name: Text; var TempBlob: Codeunit "Temp Blob")
    var
        Base64Convert: Codeunit "Base64 Convert";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Base64Convert.FromBase64(Encoded(Name), OutStr);
    end;

    procedure Encoded(Name: Text) Data: Text
    begin
        case Name of
            'tiffLe16x8':
                begin
                    Data += 'SUkqAAgAAAAKAAABBAABAAAAEAAAAAEBBAABAAAACAAAAAIBAwADAAAAhgAAAAMBAwABAAAAAQAAAAYBAwABAAAAAgAAABEBBAAB';
                    Data += 'AAAAjAAAABUBAwABAAAAAwAAABYBBAABAAAACAAAABcBBAABAAAAgAEAABwBAwABAAAAAQAAAAAAAAAIAAgACAAAAAAQAAggABAw';
                    Data += 'ABhAACBQAChgADBwADiAAECQAEigAFCwAFjAAGDQAGjgAHDwAHgAIAgQIBAgIBgwICBAIChQIDBgIDhwIECAIEiQIFCgIFiwIGDA';
                    Data += 'IGjQIHDgIHjwIIAAQBAQQBggQCAwQChAQDBQQDhgQEBwQEiAQFCQQFigQGCwQGjAQHDQQHjgQIDwQIgAYBgQYCAgYCgwYDBAYDhQ';
                    Data += 'YEBgYEhwYFCAYFiQYGCgYGiwYHDAYHjQYIDgYIjwYJAAgCAQgCgggDAwgDhAgEBQgEhggFBwgFiAgGCQgGiggHCwgHjAgIDQgIjg';
                    Data += 'gJDwgJgAoCgQoDAgoDgwoEBAoEhQoFBgoFhwoGCAoGiQoHCgoHiwoIDAoIjQoJDgoJjwoKAAwDAQwDggwEAwwEhAwFBQwFhgwGBw';
                    Data += 'wGiAwHCQwHigwICwwIjAwJDQwJjgwKDwwKgA4DgQ4EAg4Egw4FBA4FhQ4GBg4Ghw4HCA4HiQ4ICg4Iiw4JDA4JjQ4KDg4Kjw4LA=';
                end;
            'tiffBe8x4':
                begin
                    Data += 'TU0AKgAAAAgACgEAAAQAAAABAAAACAEBAAQAAAABAAAABAECAAMAAAADAAAAhgEDAAMAAAABAAEAAAEGAAMAAAABAAIAAAERAAQA';
                    Data += 'AAABAAAAjAEVAAMAAAABAAMAAAEWAAQAAAABAAAABAEXAAQAAAABAAAAYAEcAAMAAAABAAEAAAAAAAAACAAIAAgAAAAQEBAgICAw';
                    Data += 'MDBAQEBQUFBgYGBwcHAgICAwMDBAQEBQUFBgYGBwcHCAgICQkJBAQEBQUFBgYGBwcHCAgICQkJCgoKCwsLBgYGBwcHCAgICQkJCg';
                    Data += 'oKCwsLDAwMDQ0NA=';
                end;
            'tiffLzw16x8':
                begin
                    Data += 'SUkqAJQBAACAACBBAAAgQAAIDAABggAAQFAACgwAAYHAADhAAAgJAAEhQAAoLAAFhgAAwNAAGhwAA4PAAHiHAgICCZiAMDAQCAgC';
                    Data += 'AUFAQDAwCAcHCdIAQEhIQ9QCAsLAQGBgCA0NAQHBwCA8PAQRkgBAIEAMTqfkAUEAgDAoEAcGCzHAgEhAEAoJAgFhQEAwLAgGhgEA';
                    Data += '4NAgHhwEBAPAgIiTBgIUGniigDC8DgoWwwGAkHAwFBAGAsJDKqAwGhYGA4MAwHhoGBAOAwIh4GCOUYIIAUVsYDBADjCXJAEjVFA4';
                    Data += 'IAsIDNpBAGhQIA4LBAHhgcRoIBEOBAJB4IBMABQCgIKCcKAcDC7kBQEgoKDJqAsHDQIBQGhIKD2KA8LDksBQIhoKBIOBQEweBQI+';
                    Data += 'YAYAgYAcBAvoYGAJAgGAKAoGALCoNIYA0EAYA4EgYA8FA55YGARBgGASBoGATBwPweBgFQABwBwCDBhAcAkBgcC0nALAoNYMBwDQ';
                    Data += 'qzgnAPD+vccBEFgcENnATBoP8cBwFQeBwFggIAAKAAABAwABAAAAEAAAAAEBAwABAAAACAAAAAIBAwADAAAAEgIAAAMBAwABAAAA';
                    Data += 'BQAAAAYBAwABAAAAAgAAABEBBAABAAAACAAAABUBAwABAAAAAwAAABYBAwABAAAACAAAABcBBAABAAAAiwEAABwBAwABAAAAAQAA';
                    Data += 'AAAAAAAIAAgACAA=';
                end;
            'tiffHeaderOnly':
                begin
                    Data += 'SUkqAAgAAAA=';
                end;
            'tiffSigOnly':
                begin
                    Data += 'SUkqAA==';
                end;
            'tiffCut20':
                begin
                    Data += 'SUkqAAgAAAAKAAABBAABAAAAEAA=';
                end;
            'tiffGarbage':
                begin
                    Data += 'SUkqAAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PA==';
                end;
            'icoBmp16x16':
                begin
                    Data += 'AAABAAEAEBAAAAEAIABoBAAAFgAAACgAAAAQAAAAIAAAAAEAIAAAAAAAQAQAAAAAAAAAAAAAAAAAAAAAAAAA8ID/EPCA/yDwgP8w';
                    Data += '8ID/QPCA/1DwgP9g8ID/cPCA/4DwgP+Q8ID/oPCA/7DwgP/A8ID/0PCA/+DwgP/w8ID/AOCA/xDggP8g4ID/MOCA/0DggP9Q4ID/';
                    Data += 'YOCA/3DggP+A4ID/kOCA/6DggP+w4ID/wOCA/9DggP/g4ID/8OCA/wDQgP8Q0ID/INCA/zDQgP9A0ID/UNCA/2DQgP9w0ID/gNCA';
                    Data += '/5DQgP+g0ID/sNCA/8DQgP/Q0ID/4NCA//DQgP8AwID/EMCA/yDAgP8wwID/QMCA/1DAgP9gwID/cMCA/4DAgP+QwID/oMCA/7DA';
                    Data += 'gP/AwID/0MCA/+DAgP/wwID/ALCA/xCwgP8gsID/MLCA/0CwgP9QsID/YLCA/3CwgP+AsID/kLCA/6CwgP+wsID/wLCA/9CwgP/g';
                    Data += 'sID/8LCA/wCggP8QoID/IKCA/zCggP9AoID/UKCA/2CggP9woID/gKCA/5CggP+goID/sKCA/8CggP/QoID/4KCA//CggP8AkID/';
                    Data += 'EJCA/yCQgP8wkID/QJCA/1CQgP9gkID/cJCA/4CQgP+QkID/oJCA/7CQgP/AkID/0JCA/+CQgP/wkID/AICA/xCAgP8ggID/MICA';
                    Data += '/0CAgP9QgID/YICA/3CAgP+AgID/kICA/6CAgP+wgID/wICA/9CAgP/ggID/8ICA/wBwgP8QcID/IHCA/zBwgP9AcID/UHCA/2Bw';
                    Data += 'gP9wcID/gHCA/5BwgP+gcID/sHCA/8BwgP/QcID/4HCA//BwgP8AYID/EGCA/yBggP8wYID/QGCA/1BggP9gYID/cGCA/4BggP+Q';
                    Data += 'YID/oGCA/7BggP/AYID/0GCA/+BggP/wYID/AFCA/xBQgP8gUID/MFCA/0BQgP9QUID/YFCA/3BQgP+AUID/kFCA/6BQgP+wUID/';
                    Data += 'wFCA/9BQgP/gUID/8FCA/wBAgP8QQID/IECA/zBAgP9AQID/UECA/2BAgP9wQID/gECA/5BAgP+gQID/sECA/8BAgP/QQID/4ECA';
                    Data += '//BAgP8AMID/EDCA/yAwgP8wMID/QDCA/1AwgP9gMID/cDCA/4AwgP+QMID/oDCA/7AwgP/AMID/0DCA/+AwgP/wMID/ACCA/xAg';
                    Data += 'gP8gIID/MCCA/0AggP9QIID/YCCA/3AggP+AIID/kCCA/6AggP+wIID/wCCA/9AggP/gIID/8CCA/wAQgP8QEID/IBCA/zAQgP9A';
                    Data += 'EID/UBCA/2AQgP9wEID/gBCA/5AQgP+gEID/sBCA/8AQgP/QEID/4BCA//AQgP8AAID/EACA/yAAgP8wAID/QACA/1AAgP9gAID/';
                    Data += 'cACA/4AAgP+QAID/oACA/7AAgP/AAID/0ACA/+AAgP/wAID/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
                    Data += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==';
                end;
            'icoBmp32x16':
                begin
                    Data += 'AAABAAEAIBAAAAEAIABoCAAAFgAAACgAAAAgAAAAIAAAAAEAIAAAAAAAQAgAAAAAAAAAAAAAAAAAAAAAAAAA8ID/EPCA/yDwgP8w';
                    Data += '8ID/QPCA/1DwgP9g8ID/cPCA/4DwgP+Q8ID/oPCA/7DwgP/A8ID/0PCA/+DwgP/w8ID/APCA/xDwgP8g8ID/MPCA/0DwgP9Q8ID/';
                    Data += 'YPCA/3DwgP+A8ID/kPCA/6DwgP+w8ID/wPCA/9DwgP/g8ID/8PCA/wDggP8Q4ID/IOCA/zDggP9A4ID/UOCA/2DggP9w4ID/gOCA';
                    Data += '/5DggP+g4ID/sOCA/8DggP/Q4ID/4OCA//DggP8A4ID/EOCA/yDggP8w4ID/QOCA/1DggP9g4ID/cOCA/4DggP+Q4ID/oOCA/7Dg';
                    Data += 'gP/A4ID/0OCA/+DggP/w4ID/ANCA/xDQgP8g0ID/MNCA/0DQgP9Q0ID/YNCA/3DQgP+A0ID/kNCA/6DQgP+w0ID/wNCA/9DQgP/g';
                    Data += '0ID/8NCA/wDQgP8Q0ID/INCA/zDQgP9A0ID/UNCA/2DQgP9w0ID/gNCA/5DQgP+g0ID/sNCA/8DQgP/Q0ID/4NCA//DQgP8AwID/';
                    Data += 'EMCA/yDAgP8wwID/QMCA/1DAgP9gwID/cMCA/4DAgP+QwID/oMCA/7DAgP/AwID/0MCA/+DAgP/wwID/AMCA/xDAgP8gwID/MMCA';
                    Data += '/0DAgP9QwID/YMCA/3DAgP+AwID/kMCA/6DAgP+wwID/wMCA/9DAgP/gwID/8MCA/wCwgP8QsID/ILCA/zCwgP9AsID/ULCA/2Cw';
                    Data += 'gP9wsID/gLCA/5CwgP+gsID/sLCA/8CwgP/QsID/4LCA//CwgP8AsID/ELCA/yCwgP8wsID/QLCA/1CwgP9gsID/cLCA/4CwgP+Q';
                    Data += 'sID/oLCA/7CwgP/AsID/0LCA/+CwgP/wsID/AKCA/xCggP8goID/MKCA/0CggP9QoID/YKCA/3CggP+AoID/kKCA/6CggP+woID/';
                    Data += 'wKCA/9CggP/goID/8KCA/wCggP8QoID/IKCA/zCggP9AoID/UKCA/2CggP9woID/gKCA/5CggP+goID/sKCA/8CggP/QoID/4KCA';
                    Data += '//CggP8AkID/EJCA/yCQgP8wkID/QJCA/1CQgP9gkID/cJCA/4CQgP+QkID/oJCA/7CQgP/AkID/0JCA/+CQgP/wkID/AJCA/xCQ';
                    Data += 'gP8gkID/MJCA/0CQgP9QkID/YJCA/3CQgP+AkID/kJCA/6CQgP+wkID/wJCA/9CQgP/gkID/8JCA/wCAgP8QgID/IICA/zCAgP9A';
                    Data += 'gID/UICA/2CAgP9wgID/gICA/5CAgP+ggID/sICA/8CAgP/QgID/4ICA//CAgP8AgID/EICA/yCAgP8wgID/QICA/1CAgP9ggID/';
                    Data += 'cICA/4CAgP+QgID/oICA/7CAgP/AgID/0ICA/+CAgP/wgID/AHCA/xBwgP8gcID/MHCA/0BwgP9QcID/YHCA/3BwgP+AcID/kHCA';
                    Data += '/6BwgP+wcID/wHCA/9BwgP/gcID/8HCA/wBwgP8QcID/IHCA/zBwgP9AcID/UHCA/2BwgP9wcID/gHCA/5BwgP+gcID/sHCA/8Bw';
                    Data += 'gP/QcID/4HCA//BwgP8AYID/EGCA/yBggP8wYID/QGCA/1BggP9gYID/cGCA/4BggP+QYID/oGCA/7BggP/AYID/0GCA/+BggP/w';
                    Data += 'YID/AGCA/xBggP8gYID/MGCA/0BggP9QYID/YGCA/3BggP+AYID/kGCA/6BggP+wYID/wGCA/9BggP/gYID/8GCA/wBQgP8QUID/';
                    Data += 'IFCA/zBQgP9AUID/UFCA/2BQgP9wUID/gFCA/5BQgP+gUID/sFCA/8BQgP/QUID/4FCA//BQgP8AUID/EFCA/yBQgP8wUID/QFCA';
                    Data += '/1BQgP9gUID/cFCA/4BQgP+QUID/oFCA/7BQgP/AUID/0FCA/+BQgP/wUID/AECA/xBAgP8gQID/MECA/0BAgP9QQID/YECA/3BA';
                    Data += 'gP+AQID/kECA/6BAgP+wQID/wECA/9BAgP/gQID/8ECA/wBAgP8QQID/IECA/zBAgP9AQID/UECA/2BAgP9wQID/gECA/5BAgP+g';
                    Data += 'QID/sECA/8BAgP/QQID/4ECA//BAgP8AMID/EDCA/yAwgP8wMID/QDCA/1AwgP9gMID/cDCA/4AwgP+QMID/oDCA/7AwgP/AMID/';
                    Data += '0DCA/+AwgP/wMID/ADCA/xAwgP8gMID/MDCA/0AwgP9QMID/YDCA/3AwgP+AMID/kDCA/6AwgP+wMID/wDCA/9AwgP/gMID/8DCA';
                    Data += '/wAggP8QIID/ICCA/zAggP9AIID/UCCA/2AggP9wIID/gCCA/5AggP+gIID/sCCA/8AggP/QIID/4CCA//AggP8AIID/ECCA/yAg';
                    Data += 'gP8wIID/QCCA/1AggP9gIID/cCCA/4AggP+QIID/oCCA/7AggP/AIID/0CCA/+AggP/wIID/ABCA/xAQgP8gEID/MBCA/0AQgP9Q';
                    Data += 'EID/YBCA/3AQgP+AEID/kBCA/6AQgP+wEID/wBCA/9AQgP/gEID/8BCA/wAQgP8QEID/IBCA/zAQgP9AEID/UBCA/2AQgP9wEID/';
                    Data += 'gBCA/5AQgP+gEID/sBCA/8AQgP/QEID/4BCA//AQgP8AAID/EACA/yAAgP8wAID/QACA/1AAgP9gAID/cACA/4AAgP+QAID/oACA';
                    Data += '/7AAgP/AAID/0ACA/+AAgP/wAID/AACA/xAAgP8gAID/MACA/0AAgP9QAID/YACA/3AAgP+AAID/kACA/6AAgP+wAID/wACA/9AA';
                    Data += 'gP/gAID/8ACA/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
                end;
            'icoPng32x32':
                begin
                    Data += 'AAABAAEAICAAAAAAIABoAAAAFgAAAIlQTkcNChoKAAAADUlIRFIAAAAgAAAAIAgCAAAA/BjtowAAAC9JREFUeJztzTENACAAwLCR';
                    Data += 'cHAiAf8qMQFfk/4d1W79MzurPhIIBAKBQCAQCASvXCqlJkawE9sHAAAAAElFTkSuQmCC';
                end;
            'icoHeaderOnly':
                begin
                    Data += 'AAABAAEA';
                end;
            'icoSigOnly':
                begin
                    Data += 'AAABAA==';
                end;
            'icoZeroEntries':
                begin
                    Data += 'AAABAAAA';
                end;
            'icoCut30':
                begin
                    Data += 'AAABAAEAEBAAAAAAIACLAAAAFgAAAIlQTkcNChoK';
                end;
            'webpLossy16x8':
                begin
                    Data += 'UklGRlIAAABXRUJQVlA4IEYAAADwAQCdASoQAAgAAUAmJbACdLcAAZAgLcgA/v30ZWcbkykTNn+LRtpzz7/XYbzua+eXQk/8/x/Y';
                    Data += 'IyHEGv8zz0f6Qd2ZqAAA';
                end;
            'webpLossyAlpha16x8':
                begin
                    Data += 'UklGRnYAAABXRUJQVlA4WAoAAAAQAAAADwAABwAAQUxQSAoAAAABB1DkiAhERP8DVlA4IEYAAADwAQCdASoQAAgAAUAmJbACdLcA';
                    Data += 'AZAgLcgA/v30ZWcbkykTNn+LRtpzz7/XYbzua+eXQk/8/x/YIyHEGv8zz0f6Qd2ZqAAA';
                end;
            'webpLossless16x8':
                begin
                    Data += 'UklGRi4AAABXRUJQVlA4TCEAAAAvD8ABALmM6H/sIgrf/zCQSdtUSv0b7bV/FKIIMQGnOgcA';
                end;
            'webpHeaderOnly':
                begin
                    Data += 'UklGRlIAAABXRUJQ';
                end;
            'webpCut20':
                begin
                    Data += 'UklGRlIAAABXRUJQVlA4IEYAAAA=';
                end;
            'jpegSoiOnly':
                begin
                    Data += '/9g=';
                end;
            'jpegCutAfterApp0':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAA=';
                end;
            'jpegCutInSof0':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAx';
                    Data += 'NDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjL/wAARCAA=';
                end;
            'jpegCutAfterSof0':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAx';
                    Data += 'NDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjL/wAARCAAEAAgDASIAAhEBAxEB';
                end;
            'jpegCutBeforeScan':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAx';
                    Data += 'NDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjL/wAARCAAEAAgDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF';
                    Data += 'BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW';
                    Data += 'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi';
                    Data += '4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC';
                    Data += 'AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm';
                    Data += 'Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq';
                    Data += '8vP09fb3+Pn6';
                end;
            'jpegCutInScan':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAx';
                    Data += 'NDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjL/wAARCAAEAAgDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF';
                    Data += 'BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW';
                    Data += 'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi';
                    Data += '4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC';
                    Data += 'AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm';
                    Data += 'Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq';
                    Data += '8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDX8O+AvD8=';
                end;
            'jpegProgressive16x8':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAx';
                    Data += 'NDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjL/wgARCAAIABADASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAX/xAAVAQEBAAAAAAAAAAAAAAAAAAADBP/a';
                    Data += 'AAwDAQACEAMQAAABl1yQP//EABYQAAMAAAAAAAAAAAAAAAAAAAADBP/aAAgBAQABBQJcAuA//8QAFxEAAwEAAAAAAAAAAAAAAAAA';
                    Data += 'AAMEUf/aAAgBAwEBPwGCtun/xAAWEQEBAQAAAAAAAAAAAAAAAAACAAP/2gAIAQIBAT8BOqv/xAAVEAEBAAAAAAAAAAAAAAAAAAAA';
                    Data += 'Mf/aAAgBAQAGPwKI/8QAFBABAAAAAAAAAAAAAAAAAAAAEP/aAAgBAQABPyEA/9oADAMBAAIAAwAAABCP/8QAFREBAQAAAAAAAAAA';
                    Data += 'AAAAAAAAACH/2gAIAQMBAT8QiP/EABURAQEAAAAAAAAAAAAAAAAAAABR/9oACAECAQE/EL3/xAAWEAADAAAAAAAAAAAAAAAAAAAA';
                    Data += 'McH/2gAIAQEAAT8QVIqT/9k=';
                end;
            'jpegBaseline16x8':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAx';
                    Data += 'NDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjL/wAARCAAIABADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF';
                    Data += 'BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW';
                    Data += 'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi';
                    Data += '4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC';
                    Data += 'AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm';
                    Data += 'Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq';
                    Data += '8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDmNO8B9P3X6V1uneA+n7r9KKK8qli6vc4shzfFae8f/9k=';
                end;
            'bmpHeaderOnly':
                begin
                    Data += 'Qk2WAAAAAAAAADYAAAAoAAAACAAAAAQAAAABABgAAAAAAGAAAADEDgAAxA4AAAAAAAAAAAAA';
                end;
            'bmpFileHeaderOnly':
                begin
                    Data += 'Qk2WAAAAAAAAADYAAAA=';
                end;
            'bmpCutBody':
                begin
                    Data += 'Qk2WAAAAAAAAADYAAAAoAAAACAAAAAQAAAABABgAAAAAAGAAAADEDgAAxA4AAAAAAAAAAAAAAP8AA/8kBv9ICQ==';
                end;
            'bmpTopDown8x4':
                begin
                    Data += 'Qk2WAAAAAAAAADYAAAAoAAAACAAAAPz///8BABgAAAAAAGAAAADEDgAAxA4AAAAAAAAAAAAAAP8AA/8kBv9ICf9tDP+RD/+2Ev/a';
                    Data += 'Ff//AKoAAqokBKpIBqptCKqRCqq2DKraDqr/AFUAAVUkAlVIA1VtBFWRBVW2BlXaB1X/AAAAAAAkAABIAABtAACRAAC2AADaAAD/';
                end;
            'bmpTopDownHeaderOnly':
                begin
                    Data += 'Qk2WAAAAAAAAADYAAAAoAAAACAAAAPz///8BABgAAAAAAGAAAADEDgAAxA4AAAAAAAAAAAAA';
                end;
            'bmpOs2Core8x4':
                begin
                    Data += 'Qk16AAAAAAAAABoAAAAMAAAACAAEAAEAGAAAAIAQAIAgAIAwAIBAAIBQAIBgAIBwAIAAEIAQEIAgEIAwEIBAEIBQEIBgEIBwEIAA';
                    Data += 'IIAQIIAgIIAwIIBAIIBQIIBgIIBwIIAAMIAQMIAgMIAwMIBAMIBQMIBgMIBwMIA=';
                end;
            'gifSigOnly':
                begin
                    Data += 'R0lGODdh';
                end;
            'gifHeaderOnly':
                begin
                    Data += 'R0lGODdhCAAEAIQAAA==';
                end;
            'gifCutBeforeDescriptor':
                begin
                    Data += 'R0lGODdhCAAEAIQAAAAAADMAAGYAAJkAAMwAAP8AADMzAJkzAP8zAABmADNmAGZmAJlmAMxmAACZADOZAGaZAMyZAP+ZADPMAJnM';
                    Data += 'AAD/ADP/AJn/AP//AJn/M///MwAAAAAAAAAAAAAAAAAAAA==';
                end;
            'gifCutAfterDescriptor':
                begin
                    Data += 'R0lGODdhCAAEAIQAAAAAADMAAGYAAJkAAMwAAP8AADMzAJkzAP8zAABmADNmAGZmAJlmAMxmAACZADOZAGaZAMyZAP+ZADPMAJnM';
                    Data += 'AAD/ADP/AJn/AP//AJn/M///MwAAAAAAAAAAAAAAAAAAACwAAAAACAAEAAA=';
                end;
            'gifScreen20x10':
                begin
                    Data += 'R0lGODdhFAAKAIQAAAAAADMAAGYAAJkAAMwAAP8AADMzAJkzAP8zAABmADNmAGZmAJlmAMxmAACZADOZAGaZAMyZAP+ZADPMAJnM';
                    Data += 'AAD/ADP/AJn/AP//AJn/M///MwAAAAAAAAAAAAAAAAAAACwAAAAACAAEAAAIJwABBAggYAABAgUSGFCw4ACDBggcTHgAgUKECBIq';
                    Data += 'WLBwIcMFDRgCAgA7';
                end;
            'gif89a8x4':
                begin
                    Data += 'R0lGODlhCAAEAIQAAAAAADMAAGYAAJkAAMwAAP8AADMzAJkzAP8zAABmADNmAGZmAJlmAMxmAACZADOZAGaZAMyZAP+ZADPMAJnM';
                    Data += 'AAD/ADP/AJn/AP//AJn/M///MwAAAAAAAAAAAAAAAAAAACwAAAAACAAEAAAIJwABBAggYAABAgUSGFCw4ACDBggcTHgAgUKECBIq';
                    Data += 'WLBwIcMFDRgCAgA7';
                end;
            'svgOneLine':
                begin
                    Data += 'PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSI4IiBoZWlnaHQ9IjQiPjwvc3ZnPg==';
                end;
            'svgProlog':
                begin
                    Data += 'PD94bWwgdmVyc2lvbj0iMS4wIj8+CjxzdmcgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB3aWR0aD0iOCIgaGVp';
                    Data += 'Z2h0PSI0Ij4KPHJlY3Qgd2lkdGg9IjgiIGhlaWdodD0iNCIvPgo8L3N2Zz4K';
                end;
            'pbmOneLine':
                begin
                    Data += 'UDEgMiAyIDEgMCAwIDE=';
                end;
            'pbmLines':
                begin
                    Data += 'UDEKIyBjCjMgMgoxIDAgMQowIDEgMAo=';
                end;
            'pgmAscii':
                begin
                    Data += 'UDIKMyAyCjI1NQowIDEyOCAyNTUKMjU1IDEyOCAwCg==';
                end;
            'pbmBinary4x2':
                begin
                    Data += 'UDQKNCAyCqBQ';
                end;
            else
                Error('unknown image %1', Name);
        end;
    end;
}
