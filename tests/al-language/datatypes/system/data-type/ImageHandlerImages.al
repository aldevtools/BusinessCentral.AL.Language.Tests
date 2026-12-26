// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: System Application "Base64 Convert", "Temp Blob"
// Probe (al-runner issue 10021): the test images of the Image Handler Management probes as base64 text (PNG, JPEG, GIF, BMP, TIFF, ICO, WebP,
// a one-pixel PNG and BMP, truncated and damaged PNGs, plain text, zero bytes, and an empty stream). Not a test codeunit. Object id 72991.

// Test images as base64 text (made with a throwaway generator; the pixel content is a gradient).
using System.Utilities;
using System.Text;

codeunit 72991 "LT IH Images"
{
    procedure Load(Name: Text; var TempBlob: Codeunit "Temp Blob")
    var
        Base64Convert: Codeunit "Base64 Convert";
        OutStr: OutStream;
        Data: Text;
    begin
        Data := Encoded(Name);
        TempBlob.CreateOutStream(OutStr);
        if Data <> '' then
            Base64Convert.FromBase64(Data, OutStr);
    end;

    procedure Encoded(Name: Text) Data: Text
    begin
        case Name of
            'empty':
                Data := '';
            'png1x1':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC';
                end;
            'png8x4':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAECAIAAAA8r+mnAAAAJklEQVR4nGNkYGBQYWBQYWBQRSVZGEIZGBgYMRFcggkNIUsw';
                    Data += 'IyMAjY4CMg31p+8AAAAASUVORK5CYII=';
                end;
            'png4x8':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAICAIAAABRUclSAAAALUlEQVR4nI3JwQ0AEBAAwXGUQkma1CQPycVTsp/JwmSxaTrK';
                    Data += 'LRFEMxL1PfXzHPyxA0A3KqlaAAAAAElFTkSuQmCC';
                end;
            'png40x20':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAACgAAAAUCAIAAABwJOjsAAAAwklEQVR4nL2Q2QqDMBBFj3Xft1JKQSoU//8X+2AVW2OcSA0c';
                    Data += 'wmRy4XLiAAGEe+duwDTmkQOOfebii2U8irnYtcnS2AXPGj/GHvh2WBv7EFhgqzg8G+VXj8XROQzjoDGOIP4HvXKvN44hOUqn';
                    Data += 'D+waJ5Ca8BAmJcYpZALustgHoXEG+TY37asao+JixVW1FCH/6rG4XNB+X4UM42BqXEIFFTTTIOe1vB4wrqA2oVfuDxg3UEMj';
                    Data += '47n1ZGrcTsYNtFo6feANnfEbli2wYuAAAAAASUVORK5CYII=';
                end;
            'jpeg8x4':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcp';
                    Data += 'LDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjIyMjIyMjL/wAARCAAEAAgDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAA';
                    Data += 'AgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6';
                    Data += 'Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXG';
                    Data += 'x8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREA';
                    Data += 'AgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5';
                    Data += 'OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPE';
                    Data += 'xcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDX8O+AvD/yf6J+o/wooor8vxOIre0fvv72';
                    Data += 'dvD2LxH1KP7x/ez/2Q==';
                end;
            'jpeg40x20':
                begin
                    Data += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcp';
                    Data += 'LDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    Data += 'MjIyMjIyMjIyMjIyMjL/wAARCAAUACgDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAA';
                    Data += 'AgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6';
                    Data += 'Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXG';
                    Data += 'x8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREA';
                    Data += 'AgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5';
                    Data += 'OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPE';
                    Data += 'xcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDyKDRs4+WtODQ84+WuwtdGzj5a2rXQ84+X';
                    Data += '9K48JP6weXhM5t1OIg0DOPkrTg8PZx8ldsmlpCQuws/oO1XIdJmkx/CPRRiumrUwdKXs2uaXZdPV7fm/I+rwWcydnc46Lw6q';
                    Data += 'gFgFHqeKK9Ah0GOPG8Ae2OaK5JYiinaUIRfZyV/0Pp6OcPl3KFnaxcfLW2lvHHbs6ryMYoorhyuTjhpyT1UX+R/OeGk+Zali';
                    Data += 'zs4ePlrTMKRusaDAK5z370UV56k6eAlKDs9Nj6/BybmjQs7C34+SiiiurAU4exWiPpITlbc//9k=';
                end;
            'gif8x4':
                begin
                    Data += 'R0lGODdhCAAEAIQAAAAAADMAAGYAAJkAAMwAAP8AADMzAJkzAP8zAABmADNmAGZmAJlmAMxmAACZADOZAGaZAMyZAP+ZADPM';
                    Data += 'AJnMAAD/ADP/AJn/AP//AJn/M///MwAAAAAAAAAAAAAAAAAAACwAAAAACAAEAAAIJwABBAggYAABAgUSGFCw4ACDBggcTHgA';
                    Data += 'gUKECBIqWLBwIcMFDRgCAgA7';
                end;
            'gif40x20':
                begin
                    Data += 'R0lGODdhKAAUAIcAAAAAADMAAGYAAJkAAMwAAP8AAAAzADMzAGYzAABmADNmAJlmAMxmAP9mAACZADOZAGaZAJmZAMyZAP+Z';
                    Data += 'AADMAGbMAMzMAP/MAAD/AGb/AJn/AMz/AAAAM2YAM5kAM8wAM/8AMwAzMzMzM2YzM5kzM8wzM/8zMwBmMzNmM2ZmM8xmM/9m';
                    Data += 'MwCZMzOZM5mZM8yZMwDMMzPMM2bMM5nMM8zMM//MMwD/MzP/M2b/M5n/M8z/M5kAZswAZv8AZmYzZpkzZswzZv8zZjNmZmZm';
                    Data += 'ZplmZv9mZjOZZmaZZpmZZsyZZv+ZZgDMZjPMZmbMZpnMZv/MZgD/ZjP/Zmb/Zpn/Zsz/Zv//Zpkzmcwzmf8zmTNmmWZmmZlm';
                    Data += 'mcxmmf9mmTOZmWaZmcyZmf+ZmTPMmWbMmZnMmczMmf/MmTP/mWb/mZn/mcz/mf//mcwzzP8zzGZmzJlmzMxmzP9mzGaZzJmZ';
                    Data += 'zMyZzP+ZzDPMzGbMzJnMzMzMzP/MzDP/zGb/zJn/zMz/zP//zMwz//8z/5lm/8xm//9m/2aZ/5mZ//+Z/2bM/5nM/8zM///M';
                    Data += '/2b//5n//8z//////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
                    Data += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
                    Data += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
                    Data += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
                    Data += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACwAAAAAKAAUAEAI';
                    Data += '/wABCAQQgGCAgwcFKFwoYEDDARAhEhhAoKLFAgQKaEyQ4EQCFCdQiBSCYoiQISi1qNyiZcsbl2/ewHkzqCYDBg1U5FyxggIF';
                    Data += 'GDBiLGHCRIyYMWLu3LGDqEKFGTJmNHHihIzVMnjyJFJkwUINGjVqPHlioOwBAyIOiFg7QkTbEXBH+CDh44ddu0B+ANl7BciV';
                    Data += 'K1gCB3ZAuAWLFkYQGzHi5csXL3Iiy5lTyFCECC5cvHCRpHMSMGDChKZTp05ZAGcPqF39Ni4CEiNgk5g9uwQJ2yVylzBRIoiJ';
                    Data += 'HhwVnDgAUoRIESmEjDjpA+WPIUSsbNkinYsVLnCuwIHThnucOIEcJP9g4QBFi/OLFx/Rst7xnMly3hgSZFmCCwkvVORXkqSI';
                    Data += 'EiVd+MQCBTEYQZQRYjAxhhdKyXEHIohE8NQMLlCVhBNlgJFhHnnUoYgiE1xQAwYY2GBiFCieccYefOzBCCMZ4CDjFFJMkcaN';
                    Data += 'ffThRyMWbKCDDlRUQcUaaqzxx0AFIZTQkgp10FAHEHkwgAcEUPkBAR9cCcIHIBQAAghlGXAAB2MeEIAIZwowQgAjdNAmCR2Q';
                    Data += '4IGcP3gAxA5A8JAnED3wCUQQQYQZwgHDiaDAWijANYRcQ/zgAxF1EfGDFURccZ0VV3CBRaZtsNFGGwkY8NFHCoiEghDJDdEc';
                    Data += 'SkS0xJJ0W8zotN12gMAxCCGDNKBrAg4I90BIp55q0hFZfDHESm68MYeygsAhyCALMCCBfiqs8EIR/hF2GAuHpXeEEY85Jtl7';
                    Data += 'cxhiGWYvbOZZZ6KF4a4DFLAQg7wsGMjYF2J8cYeDchgSIQQUUugEEhdqqCEdetShxyGL+BRDUDAQVZRRSykF4VNRzUBVVWWQ';
                    Data += 'UQaHeXwoIlg1UIBBDDbEEMUSUYhxhhh73LEHIoxUgIMMOTQxhRNpkJFGHn3k4YgjFuhAgw5PUPHEGmaUiMENUUARhYortgij';
                    Data += 'jDjQOAUaaeTYRyMbaPAjFWQXqcYffzwSEAA7';
                end;
            'bmp8x4':
                begin
                    Data += 'Qk2WAAAAAAAAADYAAAAoAAAACAAAAAQAAAABABgAAAAAAGAAAADEDgAAxA4AAAAAAAAAAAAAAP8AA/8kBv9ICf9tDP+RD/+2';
                    Data += 'Ev/aFf//AKoAAqokBKpIBqptCKqRCqq2DKraDqr/AFUAAVUkAlVIA1VtBFWRBVW2BlXaB1X/AAAAAAAkAABIAABtAACRAAC2';
                    Data += 'AADaAAD/';
                end;
            'bmp1x1':
                begin
                    Data += 'Qk06AAAAAAAAADYAAAAoAAAAAQAAAAEAAAABABgAAAAAAAQAAADEDgAAxA4AAAAAAAAAAAAAAP8AAA==';
                end;
            'tiff8x4':
                begin
                    Data += 'SUkqAAgAAAAKAAABBAABAAAACAAAAAEBBAABAAAABAAAAAIBAwADAAAAhgAAAAMBAwABAAAAAQAAAAYBAwABAAAAAgAAABEB';
                    Data += 'BAABAAAAjAAAABUBAwABAAAAAwAAABYBBAABAAAABAAAABcBBAABAAAAYAAAABwBAwABAAAAAQAAAAAAAAAIAAgACAAAAAAk';
                    Data += 'AABIAABtAACRAAC2AADaAAD/AAAAVQAkVQFIVQJtVQORVQS2VQXaVQb/VQcAqgAkqgJIqgRtqgaRqgi2qgraqgz/qg4A/wAk';
                    Data += '/wNI/wZt/wmR/wy2/w/a/xL//xU=';
                end;
            'ico16x16':
                begin
                    Data += 'AAABAAEAEBAAAAAAIACLAAAAFgAAAIlQTkcNChoKAAAADUlIRFIAAAAQAAAAEAgCAAAAkJFoNgAAAFJJREFUeJyVy0kOgCAQ';
                    Data += 'BMBGUQQVwv8/68GEEJahJ6lrGQBZwyIDMLwSNlIddkYT7FIfDtkwnIJZcDNCuIbk4HvLEBpMuGtkeAo+vD9ViEDUhvQBGIEH';
                    Data += 'FCbUk/QAAAAASUVORK5CYII=';
                end;
            'webp8x4':
                begin
                    Data += 'UklGRjQAAABXRUJQVlA4TCgAAAAvB8AAALkyRPQ/dhHR/4BBtpEqef4yd/8KAoEUDtMTEBMggMFgifYf';
                end;
            'pngAlpha8x4':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAECAYAAACzzX7wAAAAK0lEQVR4nGNkYGD4r8LAwKDCwMCgioVmYQhlYGBgYMSJkRQw';
                    Data += 'YcVoCpgxMAA7UwMxqERDBwAAAABJRU5ErkJggg==';
                end;
            'pngTruncatedHeader':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAECAIAAAA8r+mn';
                end;
            'pngTruncatedBody':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAECAIAAAA8r+mnAAAAJklEQVR4nGNkYGBQYWBQYWBQRSVZGEIZGBgYMRFcggkNIUsw';
                    Data += 'IyMA';
                end;
            'pngBadHeaderCrc':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAECAIAAADDr+mnAAAAJklEQVR4nGNkYGBQYWBQYWBQRSVZGEIZGBgYMRFcggkNIUsw';
                    Data += 'IyMAjY4CMg31p+8AAAAASUVORK5CYII=';
                end;
            'text':
                begin
                    Data += 'dGhpcyBpcyBub3QgYW4gaW1hZ2U=';
                end;
            'zeros16':
                begin
                    Data += 'AAAAAAAAAAAAAAAAAAAAAA==';
                end;
            'png400x1':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAZAAAAABCAIAAAB/kG/JAAAAKklEQVR4nGNkYGBgYGBghJF4GJQroKJRw9WuIers4WrXEHX2';
                    Data += 'cLWLkYEBAFzWAQE2+MycAAAAAElFTkSuQmCC';
                end;
            'png1x400':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAGQCAIAAADgOp2MAAAAM0lEQVR4nGNggAFGBiYGBgYmBkYoJsSmlVp62DHqnoG3Y9Q9';
                    Data += 'Q8s9I9HPo+7Bx2Zg+M8AAMWKBRZ8XBY2AAAAAElFTkSuQmCC';
                end;
            'png400x300':
                begin
                    Data += 'iVBORw0KGgoAAAANSUhEUgAAAZAAAAEsCAIAAABi1XKVAAAD8UlEQVR4nO3UoQ0AIQDAwOclGs3+Y7ICjjS5m6CqY679ART8';
                    Data += 'rwMAbhkWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQ';
                    Data += 'YVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZ';
                    Data += 'hgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBh';
                    Data += 'WECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmG';
                    Data += 'BWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFY';
                    Data += 'QIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYF';
                    Data += 'ZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhA';
                    Data += 'hmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVk';
                    Data += 'GBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECG';
                    Data += 'YQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQY';
                    Data += 'FpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZh';
                    Data += 'ARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgW';
                    Data += 'kGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEBGYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAhmEB';
                    Data += 'GYYFZBgWkGFYQIZhARmGBWQYFpBhWECGYQEZhgVkGBaQYVhAxgEjDwKUfDYzQAAAAABJRU5ErkJggg==';
                end;
            else
                Error('unknown image %1', Name);
        end;
    end;
}
