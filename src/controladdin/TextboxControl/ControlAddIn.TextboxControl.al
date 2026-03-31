controladdin "TextboxControl"
{
    Scripts =
                './textboxControl.js',
                'https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js';
    StyleSheets =
                './textboxControl.css';
    StartupScript =
                './textboxControlStartup.js';

    RequestedHeight = 100;
    MinimumHeight = 50;
    MinimumWidth = 200;
    MaximumHeight = 500;
    VerticalStretch = true;
    HorizontalStretch = true;



    procedure refocusInput();
    procedure GetValue();

    event OnInitialized();
    event OnFocusOut(Value: Text)

}