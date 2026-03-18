using Tizen.NUI;
using Tizen.NUI.BaseComponents;

namespace MobileController
{
    class Program : NUIApplication
    {
        protected override void OnCreate()
        {
            base.OnCreate();
            
            var window = Window.Instance;
            window.BackgroundColor = Color.Black;
            
            var text = new TextLabel("Hello Toki!")
            {
                HorizontalAlignment = HorizontalAlignment.Center,
                VerticalAlignment = VerticalAlignment.Center,
                TextColor = Color.White,
                PointSize = 40,
                WidthResizePolicy = ResizePolicyType.FillToParent,
                HeightResizePolicy = ResizePolicyType.FillToParent
            };
            
            window.Add(text);
        }

        static void Main(string[] args)
        {
            var app = new Program();
            app.Run(args);
        }
    }
}
