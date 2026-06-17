#Requires -Version 3.0
# DiscordFix — Neon GUI Launcher
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$Global:RootDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$Global:BinDir   = Join-Path $Global:RootDir "bin"
$Global:PreCfgDir= Join-Path $Global:RootDir "pre-configs"
$Global:LogBuf   = [System.Collections.Generic.List[string]]::new()
$Global:ProxyItems = New-Object System.Collections.ObjectModel.ObservableCollection[Object]
$Global:ProxyPool  = $null
$Global:ProxyHandles = @()
$Global:Rng = New-Object System.Random

# ─────────────────────────── XAML ──────────────────────────────────────────
[xml]$Xaml = @'
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Title="DiscordFix Neon" Width="870" Height="595"
    MinWidth="870" MinHeight="595"
    WindowStartupLocation="CenterScreen"
    WindowStyle="None" AllowsTransparency="True"
    Background="Transparent" SnapsToDevicePixels="True">
<Window.Resources>
  <!-- ── Brushes ── -->
  <SolidColorBrush x:Key="BgDeep"    Color="#04040E"/>
  <SolidColorBrush x:Key="BgPanel"   Color="#07071A"/>
  <SolidColorBrush x:Key="NeonCyan"  Color="#00FFFF"/>
  <SolidColorBrush x:Key="NeonPurple"Color="#BB00FF"/>
  <SolidColorBrush x:Key="NeonGreen" Color="#00FF88"/>
  <SolidColorBrush x:Key="NeonOrange"Color="#FF8800"/>
  <SolidColorBrush x:Key="NeonRed"   Color="#FF2244"/>
  <SolidColorBrush x:Key="TextDim"   Color="#334466"/>
  <SolidColorBrush x:Key="TextMid"   Color="#5566AA"/>
  <SolidColorBrush x:Key="BorderDim" Color="#1A1A44"/>

  <!-- ── Neon Button (cyan) ── -->
  <Style x:Key="NBtn" TargetType="Button">
    <Setter Property="Background"       Value="Transparent"/>
    <Setter Property="Foreground"       Value="#00FFFF"/>
    <Setter Property="BorderBrush"      Value="#00AAAA"/>
    <Setter Property="BorderThickness"  Value="1"/>
    <Setter Property="FontFamily"       Value="Consolas"/>
    <Setter Property="FontSize"         Value="12"/>
    <Setter Property="Padding"          Value="12,6"/>
    <Setter Property="Cursor"           Value="Hand"/>
    <Setter Property="Focusable"        Value="False"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}"
                  BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="{TemplateBinding BorderThickness}"
                  CornerRadius="2" Padding="{TemplateBinding Padding}">
            <Border.Effect>
              <DropShadowEffect x:Name="glow" Color="#00FFFF"
                  BlurRadius="8" ShadowDepth="0" Opacity="0.45"/>
            </Border.Effect>
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b"    Property="Background"   Value="#0A1F1F"/>
              <Setter TargetName="glow" Property="BlurRadius"   Value="18"/>
              <Setter TargetName="glow" Property="Opacity"      Value="0.9"/>
            </Trigger>
            <Trigger Property="IsPressed" Value="True">
              <Setter TargetName="b" Property="Background" Value="#001010"/>
            </Trigger>
            <Trigger Property="IsEnabled" Value="False">
              <Setter Property="Foreground" Value="#2A3A4A"/>
              <Setter TargetName="b" Property="BorderBrush" Value="#1A2A3A"/>
              <Setter TargetName="glow" Property="Opacity" Value="0"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Red -->
  <Style x:Key="NBtn_Red" TargetType="Button" BasedOn="{StaticResource NBtn}">
    <Setter Property="Foreground"  Value="#FF2244"/>
    <Setter Property="BorderBrush" Value="#AA1133"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}"
                  BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="{TemplateBinding BorderThickness}"
                  CornerRadius="2" Padding="{TemplateBinding Padding}">
            <Border.Effect>
              <DropShadowEffect x:Name="glow" Color="#FF2244" BlurRadius="8" ShadowDepth="0" Opacity="0.45"/>
            </Border.Effect>
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b" Property="Background" Value="#1F0010"/>
              <Setter TargetName="glow" Property="BlurRadius" Value="18"/>
              <Setter TargetName="glow" Property="Opacity" Value="0.9"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Orange -->
  <Style x:Key="NBtn_Org" TargetType="Button" BasedOn="{StaticResource NBtn}">
    <Setter Property="Foreground"  Value="#FF8800"/>
    <Setter Property="BorderBrush" Value="#AA5500"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}"
                  BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="{TemplateBinding BorderThickness}"
                  CornerRadius="2" Padding="{TemplateBinding Padding}">
            <Border.Effect>
              <DropShadowEffect x:Name="glow" Color="#FF8800" BlurRadius="8" ShadowDepth="0" Opacity="0.45"/>
            </Border.Effect>
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b" Property="Background" Value="#1A0E00"/>
              <Setter TargetName="glow" Property="BlurRadius" Value="18"/>
              <Setter TargetName="glow" Property="Opacity" Value="0.9"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Green -->
  <Style x:Key="NBtn_Grn" TargetType="Button" BasedOn="{StaticResource NBtn}">
    <Setter Property="Foreground"  Value="#00FF88"/>
    <Setter Property="BorderBrush" Value="#00AA55"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}"
                  BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="{TemplateBinding BorderThickness}"
                  CornerRadius="2" Padding="{TemplateBinding Padding}">
            <Border.Effect>
              <DropShadowEffect x:Name="glow" Color="#00FF88" BlurRadius="8" ShadowDepth="0" Opacity="0.45"/>
            </Border.Effect>
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b" Property="Background" Value="#001A0D"/>
              <Setter TargetName="glow" Property="BlurRadius" Value="18"/>
              <Setter TargetName="glow" Property="Opacity" Value="0.9"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Purple -->
  <Style x:Key="NBtn_Pur" TargetType="Button" BasedOn="{StaticResource NBtn}">
    <Setter Property="Foreground"  Value="#BB00FF"/>
    <Setter Property="BorderBrush" Value="#7700AA"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}"
                  BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="{TemplateBinding BorderThickness}"
                  CornerRadius="2" Padding="{TemplateBinding Padding}">
            <Border.Effect>
              <DropShadowEffect x:Name="glow" Color="#BB00FF" BlurRadius="8" ShadowDepth="0" Opacity="0.45"/>
            </Border.Effect>
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b" Property="Background" Value="#110022"/>
              <Setter TargetName="glow" Property="BlurRadius" Value="18"/>
              <Setter TargetName="glow" Property="Opacity" Value="0.9"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- ListBox -->
  <Style x:Key="NList" TargetType="ListBox">
    <Setter Property="Background" Value="#06061A"/>
    <Setter Property="BorderBrush" Value="#1A1A44"/>
    <Setter Property="BorderThickness" Value="1"/>
    <Setter Property="Foreground" Value="#7788BB"/>
    <Setter Property="FontFamily" Value="Consolas"/>
    <Setter Property="FontSize" Value="12"/>
    <Setter Property="ScrollViewer.HorizontalScrollBarVisibility" Value="Disabled"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ListBox">
          <Border Background="{TemplateBinding Background}"
                  BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="{TemplateBinding BorderThickness}"
                  CornerRadius="3">
            <Border.Effect>
              <DropShadowEffect Color="#0033FF" BlurRadius="10" ShadowDepth="0" Opacity="0.2"/>
            </Border.Effect>
            <ScrollViewer Padding="0" Focusable="False">
              <ItemsPresenter/>
            </ScrollViewer>
          </Border>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="NListItem" TargetType="ListBoxItem">
    <Setter Property="Padding" Value="10,5"/>
    <Setter Property="Foreground" Value="#7788BB"/>
    <Setter Property="Background" Value="Transparent"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ListBoxItem">
          <Border x:Name="b" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}">
            <ContentPresenter/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b" Property="Background" Value="#0A0A30"/>
            </Trigger>
            <Trigger Property="IsSelected" Value="True">
              <Setter TargetName="b" Property="Background" Value="#0D0D3A"/>
              <Setter Property="Foreground" Value="#00FFFF"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Tab -->
  <Style x:Key="NTab" TargetType="TabItem">
    <Setter Property="Background" Value="#07071A"/>
    <Setter Property="Foreground" Value="#445577"/>
    <Setter Property="BorderBrush" Value="#1A1A44"/>
    <Setter Property="FontFamily" Value="Consolas"/>
    <Setter Property="FontSize" Value="12"/>
    <Setter Property="Padding" Value="16,7"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="TabItem">
          <Border x:Name="b" Background="{TemplateBinding Background}"
                  BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="1,1,1,0"
                  Padding="{TemplateBinding Padding}" Margin="2,0">
            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsSelected" Value="True">
              <Setter TargetName="b" Property="Background" Value="#0C0C28"/>
              <Setter Property="Foreground" Value="#00FFFF"/>
              <Setter TargetName="b" Property="BorderBrush" Value="#0088AA"/>
            </Trigger>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b" Property="Background" Value="#0A0A22"/>
              <Setter Property="Foreground" Value="#6699AA"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- DataGrid -->
  <Style x:Key="NGrid" TargetType="DataGrid">
    <Setter Property="Background"                         Value="#06061A"/>
    <Setter Property="BorderBrush"                        Value="#1A1A44"/>
    <Setter Property="BorderThickness"                    Value="1"/>
    <Setter Property="Foreground"                         Value="#7788BB"/>
    <Setter Property="FontFamily"                         Value="Consolas"/>
    <Setter Property="FontSize"                           Value="11"/>
    <Setter Property="RowBackground"                      Value="Transparent"/>
    <Setter Property="AlternatingRowBackground"           Value="#08082A"/>
    <Setter Property="GridLinesVisibility"                Value="Horizontal"/>
    <Setter Property="HorizontalGridLinesBrush"           Value="#1A1A44"/>
    <Setter Property="ColumnHeaderHeight"                 Value="26"/>
    <Setter Property="RowHeight"                          Value="22"/>
    <Setter Property="SelectionMode"                      Value="Single"/>
    <Setter Property="CanUserResizeRows"                  Value="False"/>
    <Setter Property="CanUserAddRows"                     Value="False"/>
    <Setter Property="HeadersVisibility"                  Value="Column"/>
  </Style>
</Window.Resources>

<!-- ── Outer glow border ── -->
<Border CornerRadius="6" BorderThickness="1" ClipToBounds="False">
  <Border.BorderBrush>
    <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#002244" Offset="0"/>
      <GradientStop Color="#440088" Offset="0.5"/>
      <GradientStop Color="#002244" Offset="1"/>
    </LinearGradientBrush>
  </Border.BorderBrush>
  <Border.Background>
    <LinearGradientBrush StartPoint="0,0" EndPoint="0.5,1">
      <GradientStop Color="#04040E" Offset="0"/>
      <GradientStop Color="#07071C" Offset="1"/>
    </LinearGradientBrush>
  </Border.Background>
  <Border.Effect>
    <DropShadowEffect Color="#5500AA" BlurRadius="35" ShadowDepth="0" Opacity="0.4"/>
  </Border.Effect>

  <Grid>
    <!-- Matrix rain background (low opacity) -->
    <Canvas x:Name="MatrixCanvas" ClipToBounds="True" Opacity="0.18" IsHitTestVisible="False"/>

    <!-- ── Title bar ── -->
    <Grid x:Name="TitleBar" Height="42" VerticalAlignment="Top" Background="#06061A">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="Auto"/>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="Auto"/>
      </Grid.ColumnDefinitions>

      <!-- Logo -->
      <StackPanel Grid.Column="0" Orientation="Horizontal" Margin="14,0" VerticalAlignment="Center">
        <TextBlock x:Name="LogoSymbol" Text="⚡" FontSize="20" Foreground="#00FFFF"
                   VerticalAlignment="Center" Margin="0,0,8,0">
          <TextBlock.Effect><DropShadowEffect Color="#00FFFF" BlurRadius="14" ShadowDepth="0"/></TextBlock.Effect>
        </TextBlock>
        <TextBlock Text="DISCORD" FontFamily="Consolas" FontSize="16" FontWeight="Bold"
                   Foreground="#00FFFF" VerticalAlignment="Center">
          <TextBlock.Effect><DropShadowEffect Color="#00FFFF" BlurRadius="10" ShadowDepth="0"/></TextBlock.Effect>
        </TextBlock>
        <TextBlock Text="FIX" FontFamily="Consolas" FontSize="16" FontWeight="Bold"
                   Foreground="#BB00FF" VerticalAlignment="Center" Margin="6,0,0,0">
          <TextBlock.Effect><DropShadowEffect Color="#BB00FF" BlurRadius="10" ShadowDepth="0"/></TextBlock.Effect>
        </TextBlock>
        <TextBlock x:Name="TxtVer" Text="" FontFamily="Consolas" FontSize="10"
                   Foreground="#2A3A55" VerticalAlignment="Bottom" Margin="8,0,0,2"/>
      </StackPanel>

      <!-- Win buttons -->
      <StackPanel Grid.Column="2" Orientation="Horizontal" Margin="0,0,8,0" VerticalAlignment="Center">
        <Button x:Name="BtnMin" Content="─" Width="28" Height="28"
                Background="Transparent" Foreground="#445577" BorderThickness="0"
                FontSize="13" Cursor="Hand" FontFamily="Consolas"/>
        <Button x:Name="BtnClose" Content="✕" Width="28" Height="28"
                Background="Transparent" Foreground="#FF2244" BorderThickness="0"
                FontSize="13" Cursor="Hand" FontFamily="Consolas" Margin="4,0,0,0"/>
      </StackPanel>
    </Grid>

    <!-- ── Status bar ── -->
    <Grid Height="24" VerticalAlignment="Bottom" Background="#05051A">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="Auto"/>
      </Grid.ColumnDefinitions>
      <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="12,0">
        <Ellipse x:Name="StatusDot" Width="7" Height="7" Fill="#FF2244" Margin="0,0,6,0">
          <Ellipse.Effect><DropShadowEffect Color="#FF2244" BlurRadius="6" ShadowDepth="0"/></Ellipse.Effect>
        </Ellipse>
        <TextBlock x:Name="TxtStatus" Text="zapret не запущен"
                   FontFamily="Consolas" FontSize="10" Foreground="#445577"/>
      </StackPanel>
      <TextBlock Grid.Column="1" x:Name="TxtProxySt" Text="прокси: не задан"
                 FontFamily="Consolas" FontSize="10" Foreground="#2A3A55"
                 VerticalAlignment="Center" Margin="0,0,12,0"/>
    </Grid>

    <!-- ── Main tabs ── -->
    <TabControl x:Name="Tabs" Margin="10,46,10,28"
                Background="Transparent" BorderBrush="#1A1A44" BorderThickness="1">
      <TabControl.Resources>
        <Style TargetType="TabPanel"><Setter Property="Background" Value="#06061A"/></Style>
      </TabControl.Resources>

      <!-- ══ TAB: ЗАПУСК ══ -->
      <TabItem Header="🚀  ЗАПУСК" Style="{StaticResource NTab}">
        <Grid Background="#07071A">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="185"/>
          </Grid.ColumnDefinitions>

          <!-- Config list -->
          <Grid Grid.Column="0" Margin="12,12,6,12">
            <Grid.RowDefinitions>
              <RowDefinition Height="Auto"/>
              <RowDefinition Height="*"/>
              <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>
            <TextBlock Grid.Row="0" Text="PRE-CONFIGS" FontFamily="Consolas" FontSize="10"
                       Foreground="#2A3A55" Margin="2,0,0,5"/>
            <ListBox Grid.Row="1" x:Name="LstCfg"
                     Style="{StaticResource NList}"
                     ItemContainerStyle="{StaticResource NListItem}"/>
            <Border Grid.Row="2" Margin="0,8,0,0" Background="#06061A"
                    BorderBrush="#1A1A44" BorderThickness="1" CornerRadius="2" Padding="8,5">
              <StackPanel Orientation="Horizontal">
                <Ellipse x:Name="RunDot" Width="7" Height="7" Fill="#FF2244" Margin="0,0,7,0"
                         VerticalAlignment="Center">
                  <Ellipse.Effect><DropShadowEffect Color="#FF2244" BlurRadius="5" ShadowDepth="0"/></Ellipse.Effect>
                </Ellipse>
                <TextBlock x:Name="TxtRun" Text="winws.exe не запущен"
                           FontFamily="Consolas" FontSize="10" Foreground="#445577"/>
              </StackPanel>
            </Border>
          </Grid>

          <!-- Buttons -->
          <StackPanel Grid.Column="1" Margin="6,12,12,12">
            <TextBlock Text="УПРАВЛЕНИЕ" FontFamily="Consolas" FontSize="10"
                       Foreground="#2A3A55" Margin="0,0,0,8"/>
            <Button x:Name="BtnLaunch"  Content="▶  ЗАПУСТИТЬ"      Style="{StaticResource NBtn}"     Width="162" Margin="0,3"/>
            <Button x:Name="BtnStop"    Content="■  ОСТАНОВИТЬ"      Style="{StaticResource NBtn_Red}" Width="162" Margin="0,3"/>
            <Button x:Name="BtnSvcAdd"  Content="⚙  В АВТОЗАПУСК"    Style="{StaticResource NBtn_Org}" Width="162" Margin="0,3"/>
            <Button x:Name="BtnSvcDel"  Content="✕  УБРАТЬ СЛУЖБУ"   Style="{StaticResource NBtn_Red}" Width="162" Margin="0,3"/>
            <Separator Margin="0,10" Background="#1A1A44"/>
            <TextBlock Text="УТИЛИТЫ" FontFamily="Consolas" FontSize="10"
                       Foreground="#2A3A55" Margin="0,0,0,8"/>
            <Button x:Name="BtnGame"    Content="🎮  ИГР. РЕЖИМ: ВЫКЛ" Style="{StaticResource NBtn_Org}" Width="162" Margin="0,3" FontSize="11"/>
            <Button x:Name="BtnBChk"    Content="🔍  BLOCKCHECK"        Style="{StaticResource NBtn}"     Width="162" Margin="0,3" Foreground="#7788BB" BorderBrush="#334466"/>
            <Separator Margin="0,10" Background="#1A1A44"/>
            <Button x:Name="BtnCMD"     Content="»  CMD МЕНЮ"           Style="{StaticResource NBtn}"     Width="162" Margin="0,3" Foreground="#334466" BorderBrush="#1A2A3A"/>
          </StackPanel>
        </Grid>
      </TabItem>

      <!-- ══ TAB: ПРОКСИ ══ -->
      <TabItem Header="🌐  ПРОКСИ" Style="{StaticResource NTab}">
        <Grid Background="#07071A">
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
          </Grid.RowDefinitions>

          <!-- Controls row -->
          <Border Grid.Row="0" Margin="12,10,12,0" Background="#06061A"
                  BorderBrush="#1A1A44" BorderThickness="1" CornerRadius="3" Padding="10,7">
            <Grid>
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
              </Grid.ColumnDefinitions>
              <WrapPanel Grid.Column="0" VerticalAlignment="Center">
                <TextBlock Text="ИСТОЧНИКИ: " FontFamily="Consolas" FontSize="10"
                           Foreground="#2A3A55" VerticalAlignment="Center"/>
                <CheckBox x:Name="ChkGH"    Content="GitHub"      IsChecked="True" Foreground="#445577" FontFamily="Consolas" FontSize="10" Margin="4,0,8,0" VerticalAlignment="Center"/>
                <CheckBox x:Name="ChkPS"    Content="ProxyScrape" IsChecked="True" Foreground="#445577" FontFamily="Consolas" FontSize="10" Margin="0,0,8,0" VerticalAlignment="Center"/>
                <CheckBox x:Name="ChkS5"    Content="SOCKS5"      IsChecked="False" Foreground="#445577" FontFamily="Consolas" FontSize="10" VerticalAlignment="Center"/>
              </WrapPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal">
                <Button x:Name="BtnPFetch" Content="⟳  ПОЛУЧИТЬ"    Style="{StaticResource NBtn}"     Margin="0,0,5,0" Padding="9,5"/>
                <Button x:Name="BtnPTest"  Content="⚡  ТЕСТ ВСЕХ"   Style="{StaticResource NBtn_Pur}" Margin="0,0,5,0" Padding="9,5"/>
                <Button x:Name="BtnPApply" Content="✓  ПРИМЕНИТЬ"    Style="{StaticResource NBtn_Grn}" Padding="9,5"/>
                <Button x:Name="BtnPClear" Content="✕  СБРОС ПРОКСИ" Style="{StaticResource NBtn_Red}" Margin="5,0,0,0" Padding="9,5"/>
              </StackPanel>
            </Grid>
          </Border>

          <!-- Proxy table -->
          <DataGrid Grid.Row="1" x:Name="ProxyGrid"
                    Margin="12,8,12,0" Style="{StaticResource NGrid}"
                    AutoGenerateColumns="False" IsReadOnly="True"
                    SelectionUnit="FullRow" CanUserSortColumns="True">
            <DataGrid.Columns>
              <DataGridTextColumn Header="IP:PORT"   Binding="{Binding Address}" Width="155"/>
              <DataGridTextColumn Header="ТИП"       Binding="{Binding Type}"    Width="60"/>
              <DataGridTextColumn Header="ПИНГ"      Binding="{Binding Ping}"    Width="75" SortMemberPath="PingMs"/>
              <DataGridTextColumn Header="СКОРОСТЬ"  Binding="{Binding Speed}"   Width="85"/>
              <DataGridTextColumn Header="СТАТУС"    Binding="{Binding Status}"  Width="80"/>
              <DataGridTextColumn Header="ИСТОЧНИК"  Binding="{Binding Source}"  Width="*"/>
            </DataGrid.Columns>
          </DataGrid>

          <!-- Proxy status bar -->
          <Border Grid.Row="2" Margin="12,6,12,8" Background="#06061A"
                  BorderBrush="#1A1A44" BorderThickness="1" CornerRadius="2" Padding="10,5">
            <Grid>
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="200"/>
              </Grid.ColumnDefinitions>
              <TextBlock x:Name="TxtPCount" Text="прокси: 0 загружено | 0 проверено | 0 рабочих"
                         FontFamily="Consolas" FontSize="10" Foreground="#445577" VerticalAlignment="Center"/>
              <ProgressBar Grid.Column="1" x:Name="PBar" Value="0" Maximum="100"
                           Height="7" Background="#0A0A20" BorderBrush="#1A1A44"
                           VerticalAlignment="Center">
                <ProgressBar.Foreground>
                  <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                    <GradientStop Color="#5500AA" Offset="0"/>
                    <GradientStop Color="#BB00FF" Offset="1"/>
                  </LinearGradientBrush>
                </ProgressBar.Foreground>
              </ProgressBar>
            </Grid>
          </Border>
        </Grid>
      </TabItem>

      <!-- ══ TAB: СТАТУС ══ -->
      <TabItem Header="📊  СТАТУС" Style="{StaticResource NTab}">
        <Grid Background="#07071A">
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
          </Grid.RowDefinitions>

          <UniformGrid Grid.Row="0" Columns="3" Margin="12,12,12,6">
            <Border Margin="0,0,5,0" Background="#06061A" BorderBrush="#1A1A44"
                    BorderThickness="1" CornerRadius="3" Padding="12,9">
              <StackPanel>
                <TextBlock Text="ZAPRET SERVICE" FontFamily="Consolas" FontSize="9" Foreground="#2A3A55"/>
                <TextBlock x:Name="TxtZSt" Text="НЕ ЗАПУЩЕН" FontFamily="Consolas"
                           FontSize="15" FontWeight="Bold" Foreground="#FF2244" Margin="0,3,0,0">
                  <TextBlock.Effect><DropShadowEffect Color="#FF2244" BlurRadius="8" ShadowDepth="0"/></TextBlock.Effect>
                </TextBlock>
              </StackPanel>
            </Border>
            <Border Margin="3,0" Background="#06061A" BorderBrush="#1A1A44"
                    BorderThickness="1" CornerRadius="3" Padding="12,9">
              <StackPanel>
                <TextBlock Text="WINDIVERT" FontFamily="Consolas" FontSize="9" Foreground="#2A3A55"/>
                <TextBlock x:Name="TxtWDSt" Text="НЕТ" FontFamily="Consolas"
                           FontSize="15" FontWeight="Bold" Foreground="#FF2244" Margin="0,3,0,0"/>
              </StackPanel>
            </Border>
            <Border Margin="5,0,0,0" Background="#06061A" BorderBrush="#1A1A44"
                    BorderThickness="1" CornerRadius="3" Padding="12,9">
              <StackPanel>
                <TextBlock Text="КОНФИГ" FontFamily="Consolas" FontSize="9" Foreground="#2A3A55"/>
                <TextBlock x:Name="TxtCfgSt" Text="—" FontFamily="Consolas"
                           FontSize="12" Foreground="#7788BB" Margin="0,3,0,0" TextWrapping="Wrap"/>
              </StackPanel>
            </Border>
          </UniformGrid>

          <Border Grid.Row="1" Margin="12,0,12,12" Background="#04040E"
                  BorderBrush="#1A1A44" BorderThickness="1" CornerRadius="3">
            <Border.Effect>
              <DropShadowEffect Color="#0000AA" BlurRadius="6" ShadowDepth="0" Opacity="0.2"/>
            </Border.Effect>
            <ScrollViewer x:Name="LogSV" VerticalScrollBarVisibility="Auto">
              <TextBlock x:Name="TxtLog" FontFamily="Consolas" FontSize="11"
                         Foreground="#3A4A77" Margin="10,8" TextWrapping="Wrap"/>
            </ScrollViewer>
          </Border>
        </Grid>
      </TabItem>

      <!-- ══ TAB: НАСТРОЙКИ ══ -->
      <TabItem Header="⚙  НАСТРОЙКИ" Style="{StaticResource NTab}">
        <Grid Background="#07071A" Margin="14">
          <StackPanel>
            <TextBlock Text="DNS СЕРВЕРА" FontFamily="Consolas" FontSize="10" Foreground="#2A3A55" Margin="0,0,0,6"/>
            <Border Background="#06061A" BorderBrush="#1A1A44" BorderThickness="1"
                    CornerRadius="3" Padding="12,9" Margin="0,0,0,14">
              <StackPanel Orientation="Horizontal">
                <TextBlock Text="DNS:" FontFamily="Consolas" FontSize="12" Foreground="#445577"
                           VerticalAlignment="Center" Width="40"/>
                <ComboBox x:Name="CmbDns" Width="240" Background="#08081A" Foreground="#7788BB"
                          BorderBrush="#1A1A44" FontFamily="Consolas" FontSize="12">
                  <ComboBoxItem Content="1.1.1.1  —  Cloudflare (рекомендован)" IsSelected="True"/>
                  <ComboBoxItem Content="8.8.8.8  —  Google"/>
                  <ComboBoxItem Content="9.9.9.9  —  Quad9"/>
                  <ComboBoxItem Content="77.88.8.8  —  Yandex"/>
                  <ComboBoxItem Content="94.140.14.14  —  AdGuard"/>
                </ComboBox>
                <Button x:Name="BtnDns" Content="ПРИМЕНИТЬ" Style="{StaticResource NBtn}" Margin="10,0,0,0" Padding="10,5"/>
              </StackPanel>
            </Border>

            <TextBlock Text="ДОПОЛНИТЕЛЬНО" FontFamily="Consolas" FontSize="10" Foreground="#2A3A55" Margin="0,0,0,6"/>
            <StackPanel Orientation="Horizontal">
              <Button x:Name="BtnIpset"  Content="⟳  ОБНОВИТЬ IP-ЛИСТЫ"     Style="{StaticResource NBtn}"     Margin="0,0,8,0" Padding="11,6"/>
              <Button x:Name="BtnCache"  Content="🗑  КЭШ DISCORD"           Style="{StaticResource NBtn_Org}" Margin="0,0,8,0" Padding="11,6"/>
              <Button x:Name="BtnHosts"  Content="📋  ХОСТЫ DISCORD"         Style="{StaticResource NBtn}"     Padding="11,6"/>
            </StackPanel>
          </StackPanel>
        </Grid>
      </TabItem>
    </TabControl>
  </Grid>
</Border>
</Window>
'@

# ─────────────────────────── Load Window ───────────────────────────────────
$reader = New-Object System.Xml.XmlNodeReader $Xaml
try {
    $W = [Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show("Ошибка загрузки XAML:`n$_", "Ошибка")
    exit 1
}

# ── Control references ──
function ctrl($n) { $W.FindName($n) }
$MatrixCanvas = ctrl 'MatrixCanvas'
$TitleBar     = ctrl 'TitleBar'
$LstCfg       = ctrl 'LstCfg'
$TxtRun       = ctrl 'TxtRun'
$RunDot       = ctrl 'RunDot'
$TxtStatus    = ctrl 'TxtStatus'
$StatusDot    = ctrl 'StatusDot'
$TxtProxySt   = ctrl 'TxtProxySt'
$TxtVer       = ctrl 'TxtVer'
$ProxyGrid    = ctrl 'ProxyGrid'
$TxtPCount    = ctrl 'TxtPCount'
$PBar         = ctrl 'PBar'
$TxtLog       = ctrl 'TxtLog'
$LogSV        = ctrl 'LogSV'
$TxtZSt       = ctrl 'TxtZSt'
$TxtWDSt      = ctrl 'TxtWDSt'
$TxtCfgSt     = ctrl 'TxtCfgSt'

# ─────────────────────────── Helpers ───────────────────────────────────────
function Log([string]$msg, [string]$pfx = "INFO") {
    $ts   = Get-Date -Format "HH:mm:ss"
    $line = "[$ts][$pfx] $msg"
    $Global:LogBuf.Add($line)
    $W.Dispatcher.Invoke([Action]{
        $TxtLog.Text = ($Global:LogBuf | Select-Object -Last 120) -join "`n"
        $LogSV.ScrollToBottom()
    }, "Background")
}

function NeonColor([string]$hex) {
    $c = [System.Windows.Media.ColorConverter]::ConvertFromString($hex)
    New-Object System.Windows.Media.SolidColorBrush $c
}
function GlowBrush([string]$hex) {
    $eff = New-Object System.Windows.Media.Effects.DropShadowEffect
    $eff.Color = [System.Windows.Media.ColorConverter]::ConvertFromString($hex)
    $eff.BlurRadius = 8; $eff.ShadowDepth = 0; $eff
}

# ─────────────────────────── Matrix Rain ───────────────────────────────────
$matChars = "01アイウエオカキクケコ∆∑√∞≤≥ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
$matTimer = New-Object System.Windows.Threading.DispatcherTimer
$matTimer.Interval = [TimeSpan]::FromMilliseconds(90)
$matTimer.Add_Tick({
    $cv = $MatrixCanvas
    $w  = $cv.ActualWidth;  if ($w -lt 10) { return }
    $h  = $cv.ActualHeight; if ($h -lt 10) { return }

    # Remove completed (faded or below canvas)
    $dead = @()
    foreach ($child in $cv.Children) {
        $ty = 0
        if ($child.RenderTransform -and $child.RenderTransform -isnot [System.Windows.Media.MatrixTransform]) {
            $ty = $child.RenderTransform.Y
        }
        if ($child.Opacity -lt 0.02 -or ([System.Windows.Controls.Canvas]::GetTop($child) + $ty) -gt ($h + 20)) {
            $dead += $child
        }
    }
    foreach ($d in $dead) { $cv.Children.Remove($d) }

    # Spawn new drop
    if ($cv.Children.Count -lt 90) {
        $col  = [int]($Global:Rng.Next(0, [int]($w / 14)) * 14)
        $char = [string]$matChars[$Global:Rng.Next($matChars.Length)]

        $tb = New-Object System.Windows.Controls.TextBlock
        $tb.Text = $char
        $tb.FontFamily = New-Object System.Windows.Media.FontFamily("Consolas")
        $tb.FontSize = 13
        $tb.Width = 14
        $tb.TextAlignment = "Center"

        if ($Global:Rng.Next(12) -eq 0) {
            $tb.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Colors]::White)
            $tb.Opacity = 0.9
        } elseif ($Global:Rng.Next(8) -eq 0) {
            $tb.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Colors]::Cyan)
            $tb.Opacity = 0.7
        } else {
            $g = [byte]$Global:Rng.Next(160, 255)
            $b = [byte]$Global:Rng.Next(0, 80)
            $col2 = [System.Windows.Media.Color]::FromRgb(0, $g, $b)
            $tb.Foreground = New-Object System.Windows.Media.SolidColorBrush($col2)
            $tb.Opacity = 0.6
        }

        [System.Windows.Controls.Canvas]::SetLeft($tb, $col)
        [System.Windows.Controls.Canvas]::SetTop($tb, -16)

        $tf = New-Object System.Windows.Media.TranslateTransform
        $tb.RenderTransform = $tf
        $cv.Children.Add($tb) | Out-Null

        $dur = [System.Windows.Duration]::new([TimeSpan]::FromMilliseconds($Global:Rng.Next(3500, 7500)))
        $fall = New-Object System.Windows.Media.Animation.DoubleAnimation
        $fall.To = $h + 30; $fall.Duration = $dur
        $tf.BeginAnimation([System.Windows.Media.TranslateTransform]::YProperty, $fall)

        $fade = New-Object System.Windows.Media.Animation.DoubleAnimation
        $fade.From = $tb.Opacity; $fade.To = 0.0
        $fade.BeginTime = [TimeSpan]::FromMilliseconds($Global:Rng.Next(1800, 4000))
        $fade.Duration  = [System.Windows.Duration]::new([TimeSpan]::FromMilliseconds($Global:Rng.Next(800, 2000)))
        $tb.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $fade)
    }
})

# ─────────────────────────── Logo pulse ────────────────────────────────────
$logoEff = New-Object System.Windows.Media.Effects.DropShadowEffect
$logoEff.Color = [System.Windows.Media.Colors]::Cyan
$logoEff.BlurRadius = 12; $logoEff.ShadowDepth = 0
(ctrl 'LogoSymbol').Effect = $logoEff

$pulseAnim = New-Object System.Windows.Media.Animation.DoubleAnimation
$pulseAnim.From = 8; $pulseAnim.To = 22
$pulseAnim.Duration = [System.Windows.Duration]::new([TimeSpan]::FromSeconds(1.6))
$pulseAnim.AutoReverse = $true
$pulseAnim.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever
$logoEff.BeginAnimation(
    [System.Windows.Media.Effects.DropShadowEffect]::BlurRadiusProperty, $pulseAnim)

# ─────────────────────────── Config list ───────────────────────────────────
$TxtVer.Text = "v10.2.0"
if (Test-Path $Global:PreCfgDir) {
    Get-ChildItem $Global:PreCfgDir -Filter "*.bat" | Sort-Object Name | ForEach-Object {
        $LstCfg.Items.Add($_.Name) | Out-Null
    }
    if ($LstCfg.Items.Count -gt 0) { $LstCfg.SelectedIndex = 0 }
}

# ─────────────────────────── Status timer ──────────────────────────────────
$stTimer = New-Object System.Windows.Threading.DispatcherTimer
$stTimer.Interval = [TimeSpan]::FromSeconds(2)
$stTimer.Add_Tick({
    $running = [bool](Get-Process winws -ErrorAction SilentlyContinue)
    $svc     = [bool](Get-Service zapret -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' })
    $wd      = [bool](Get-Service WinDivert -ErrorAction SilentlyContinue)

    if ($running) {
        $TxtRun.Text  = "winws.exe ЗАПУЩЕН"
        $RunDot.Fill  = NeonColor "#00FF88"
        $TxtStatus.Text  = "zapret работает"
        $StatusDot.Fill  = NeonColor "#00FF88"
        $TxtZSt.Text  = "ЗАПУЩЕН"
        $TxtZSt.Foreground = NeonColor "#00FF88"
    } else {
        $TxtRun.Text  = "winws.exe не запущен"
        $RunDot.Fill  = NeonColor "#FF2244"
        $TxtStatus.Text  = "zapret не запущен"
        $StatusDot.Fill  = NeonColor "#FF2244"
        $TxtZSt.Text  = "НЕ ЗАПУЩЕН"
        $TxtZSt.Foreground = NeonColor "#FF2244"
    }

    if ($wd) { $TxtWDSt.Text = "АКТИВЕН";  $TxtWDSt.Foreground = NeonColor "#00FF88" }
    else      { $TxtWDSt.Text = "НЕТ";     $TxtWDSt.Foreground = NeonColor "#FF2244" }

    # Game mode status
    $gmFile = Join-Path $Global:BinDir "gmode.flag"
    $gmOn   = Test-Path $gmFile
    $gmBtn  = ctrl 'BtnGame'
    if ($gmOn) {
        $gmBtn.Content = "🎮  ИГР. РЕЖИМ: ВКЛ"
        $gmBtn.Foreground = NeonColor "#00FF88"
    } else {
        $gmBtn.Content = "🎮  ИГР. РЕЖИМ: ВЫКЛ"
        $gmBtn.Foreground = NeonColor "#FF8800"
    }

    # Installed service config
    try {
        $reg = (Get-ItemProperty "HKLM:\System\CurrentControlSet\Services\zapret" -Name "zapret-discordfix" -EA Stop)."zapret-discordfix"
        $TxtCfgSt.Text = $reg
    } catch { $TxtCfgSt.Text = "—" }
})

# ─────────────────────────── Proxy data ────────────────────────────────────
$ProxyGrid.ItemsSource = $Global:ProxyItems

$proxySources = @(
    @{ Name="TheSpeedX/HTTP";  Url="https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/http.txt";            Type="HTTP";   Tag="github" },
    @{ Name="monosans/HTTP";   Url="https://raw.githubusercontent.com/monosans/proxy-list/main/proxies/http.txt";        Type="HTTP";   Tag="github" },
    @{ Name="ShiftyTR/HTTP";   Url="https://raw.githubusercontent.com/ShiftyTR/Proxy-List/master/http.txt";              Type="HTTP";   Tag="github" },
    @{ Name="jetkai/HTTP";     Url="https://raw.githubusercontent.com/jetkai/proxy-list/main/online-proxies/txt/proxies-http.txt"; Type="HTTP"; Tag="github" },
    @{ Name="ProxyScrape";     Url="https://api.proxyscrape.com/v2/?request=getproxies&protocol=http&timeout=10000&country=all&ssl=all&anonymity=all"; Type="HTTP"; Tag="proxyscrape" },
    @{ Name="TheSpeedX/SOCKS5";Url="https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/socks5.txt";           Type="SOCKS5"; Tag="socks" },
    @{ Name="hookzof/SOCKS5";  Url="https://raw.githubusercontent.com/hookzof/socks5_list/master/proxy.txt";             Type="SOCKS5"; Tag="socks" }
)

function Update-ProxyCount {
    $total  = $Global:ProxyItems.Count
    $tested = ($Global:ProxyItems | Where-Object { $_.PingMs -ne $null }).Count
    $ok     = ($Global:ProxyItems | Where-Object { $_.Status -eq "✓ OK" }).Count
    $TxtPCount.Text = "прокси: $total загружено  |  $tested проверено  |  $ok рабочих"
    if ($total -gt 0) { $PBar.Value = [math]::Round($tested / $total * 100) }
}

# ─────────────────────────── Event handlers ────────────────────────────────

# Drag window
$TitleBar.Add_MouseLeftButtonDown({ $W.DragMove() })
(ctrl 'BtnMin').Add_Click({ $W.WindowState = "Minimized" })
(ctrl 'BtnClose').Add_Click({
    $matTimer.Stop(); $stTimer.Stop()
    if ($Global:ProxyPool) { $Global:ProxyPool.Close(); $Global:ProxyPool.Dispose() }
    $W.Close()
})

# ── Launch / Stop ──
(ctrl 'BtnLaunch').Add_Click({
    $sel = $LstCfg.SelectedItem
    if (-not $sel) { [System.Windows.MessageBox]::Show("Выбери конфиг из списка.", "DiscordFix"); return }
    $bat = Join-Path $Global:PreCfgDir $sel
    if (-not (Test-Path $bat)) { [System.Windows.MessageBox]::Show("Файл не найден: $bat"); return }
    Stop-Process -Name winws -Force -ErrorAction SilentlyContinue
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$bat`"" -Verb RunAs -WindowStyle Minimized
    Log "Запущен конфиг: $sel"
})

(ctrl 'BtnStop').Add_Click({
    Stop-Process -Name winws -Force -ErrorAction SilentlyContinue
    Log "winws.exe остановлен"
})

# ── Service install/remove ──
(ctrl 'BtnSvcAdd').Add_Click({
    $sel = $LstCfg.SelectedItem
    if (-not $sel) { [System.Windows.MessageBox]::Show("Выбери конфиг.", "DiscordFix"); return }
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$Global:RootDir\service.bat`" 1" -Verb RunAs
    Log "Открыт service.bat — установка службы"
})
(ctrl 'BtnSvcDel').Add_Click({
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$Global:RootDir\service.bat`" 2" -Verb RunAs
    Log "Открыт service.bat — удаление службы"
})

# ── Game mode ──
(ctrl 'BtnGame').Add_Click({
    $f = Join-Path $Global:BinDir "gmode.flag"
    if (Test-Path $f) { Remove-Item $f -Force; Log "Игровой режим ВЫКЛЮЧЕН" }
    else              { New-Item $f -ItemType File -Force | Out-Null; Log "Игровой режим ВКЛЮЧЁН" }
})

# ── Blockcheck / CMD ──
(ctrl 'BtnBChk').Add_Click({
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$Global:RootDir\blockcheck.cmd`"" -Verb RunAs
})
(ctrl 'BtnCMD').Add_Click({
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$Global:RootDir\service.bat`"" -Verb RunAs
    Log "Открыт CMD-интерфейс (service.bat)"
})

# ── DNS ──
(ctrl 'BtnDns').Add_Click({
    $dns = (ctrl 'CmbDns').Text -replace " .*", ""
    try {
        Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
            Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses $dns -ErrorAction SilentlyContinue
        }
        Log "DNS установлен: $dns"
        [System.Windows.MessageBox]::Show("DNS установлен: $dns", "OK")
    } catch {
        netsh interface ip set dns "Wi-Fi" static $dns 2>$null
        netsh interface ip set dns "Ethernet" static $dns 2>$null
        Log "DNS (netsh): $dns"
    }
})

# ── Ipset update / Discord cache / hosts ──
(ctrl 'BtnIpset').Add_Click({
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$Global:RootDir\service.bat`" 9" -Verb RunAs
})
(ctrl 'BtnCache').Add_Click({
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$Global:RootDir\service.bat`" 12" -Verb RunAs
})
(ctrl 'BtnHosts').Add_Click({
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$Global:RootDir\service.bat`" 10" -Verb RunAs
})

# ═══════════════════════════ PROXY EVENTS ═══════════════════════════════════

(ctrl 'BtnPFetch').Add_Click({
    $useGH = (ctrl 'ChkGH').IsChecked
    $usePS = (ctrl 'ChkPS').IsChecked
    $useS5 = (ctrl 'ChkS5').IsChecked

    $Global:ProxyItems.Clear()
    $PBar.Value = 0
    Log "Загрузка прокси-листов..."

    $job = [PowerShell]::Create()
    $job.RunspacePool = [RunspaceFactory]::CreateRunspacePool(1, 4)
    $job.RunspacePool.Open()

    $fetchScript = {
        param($sources, $useGH, $usePS, $useS5)
        $all = @()
        foreach ($src in $sources) {
            $skip = $false
            if ($src.Tag -eq "github"      -and -not $useGH) { $skip = $true }
            if ($src.Tag -eq "proxyscrape" -and -not $usePS) { $skip = $true }
            if ($src.Tag -eq "socks"       -and -not $useS5) { $skip = $true }
            if ($skip) { continue }
            try {
                $wc = New-Object System.Net.WebClient
                $wc.Headers.Add("User-Agent", "Mozilla/5.0")
                $txt = $wc.DownloadString($src.Url)
                $lines = $txt -split "`n" |
                         ForEach-Object { $_.Trim() } |
                         Where-Object { $_ -match "^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}:\d{2,5}$" }
                foreach ($l in $lines) {
                    $all += [PSCustomObject]@{ Address=$l; Type=$src.Type; Source=$src.Name }
                }
            } catch {}
        }
        return ($all | Sort-Object Address -Unique)
    }

    $null = $job.AddScript($fetchScript).AddArgument($proxySources).AddArgument($useGH).AddArgument($usePS).AddArgument($useS5)
    $handle = $job.BeginInvoke()

    # Poll for completion
    $fetchTimer = New-Object System.Windows.Threading.DispatcherTimer
    $fetchTimer.Interval = [TimeSpan]::FromMilliseconds(400)
    $fetchTimer.Add_Tick({
        if (-not $handle.IsCompleted) { return }
        $fetchTimer.Stop()
        $results = $job.EndInvoke($handle)
        $job.Dispose()

        foreach ($r in $results) {
            $item = [PSCustomObject]@{
                Address = $r.Address
                Type    = $r.Type
                Ping    = "—"
                PingMs  = [int]::MaxValue
                Speed   = "—"
                Status  = "?"
                Source  = $r.Source
            }
            $Global:ProxyItems.Add($item) | Out-Null
        }
        Update-ProxyCount
        Log "Загружено прокси: $($Global:ProxyItems.Count)"
    })
    $fetchTimer.Start()
})

(ctrl 'BtnPTest').Add_Click({
    if ($Global:ProxyItems.Count -eq 0) {
        [System.Windows.MessageBox]::Show("Сначала загрузи прокси.", "DiscordFix"); return
    }
    Log "Тест прокси ($($Global:ProxyItems.Count) адресов)..."

    $testScript = {
        param($addr, $type)
        $res = @{ Address=$addr; PingMs=$null; Speed="—"; Status="✗ DEAD" }
        try {
            $parts = $addr -split ":"
            $ip    = $parts[0]
            $port  = [int]$parts[1]
            $tcp   = New-Object System.Net.Sockets.TcpClient
            $sw    = [System.Diagnostics.Stopwatch]::StartNew()
            $ar    = $tcp.BeginConnect($ip, $port, $null, $null)
            $ok    = $ar.AsyncWaitHandle.WaitOne(4000)
            $sw.Stop()
            if ($ok -and $tcp.Connected) {
                $tcp.EndConnect($ar)
                $ms = $sw.ElapsedMilliseconds
                $res.PingMs = [int]$ms
                $res.Speed  = if ($ms -lt 400) { "быстрый" } elseif ($ms -lt 1500) { "средний" } else { "медленный" }
                $res.Status = "✓ OK"
            }
            $tcp.Close()
        } catch {}
        return $res
    }

    if ($Global:ProxyPool) { $Global:ProxyPool.Close(); $Global:ProxyPool.Dispose() }
    $Global:ProxyPool = [RunspaceFactory]::CreateRunspacePool(1, 20)
    $Global:ProxyPool.Open()
    $Global:ProxyHandles = @()

    $snapshot = @($Global:ProxyItems)
    foreach ($item in $snapshot) {
        $ps = [PowerShell]::Create()
        $ps.RunspacePool = $Global:ProxyPool
        $null = $ps.AddScript($testScript).AddArgument($item.Address).AddArgument($item.Type)
        $Global:ProxyHandles += @{ PS=$ps; Handle=$ps.BeginInvoke(); Item=$item }
    }

    $total    = $snapshot.Count
    $checked  = 0
    $pollTimer = New-Object System.Windows.Threading.DispatcherTimer
    $pollTimer.Interval = [TimeSpan]::FromMilliseconds(150)
    $pollTimer.Add_Tick({
        $done = @($Global:ProxyHandles | Where-Object { $_.Handle.IsCompleted })
        foreach ($h in $done) {
            try {
                $r = $h.PS.EndInvoke($h.Handle)
                $h.Item.PingMs  = $r.PingMs
                $h.Item.Ping    = if ($r.PingMs) { "$($r.PingMs) ms" } else { "timeout" }
                $h.Item.Speed   = $r.Speed
                $h.Item.Status  = $r.Status
                $checked++
                $h.PS.Dispose()
            } catch { $checked++ }
        }
        $Global:ProxyHandles = @($Global:ProxyHandles | Where-Object { -not $_.Handle.IsCompleted })

        $PBar.Value = if ($total -gt 0) { [math]::Round($checked / $total * 100) } else { 0 }
        Update-ProxyCount

        if ($Global:ProxyHandles.Count -eq 0) {
            $pollTimer.Stop()
            # Sort by ping ascending
            $sorted = @($Global:ProxyItems | Sort-Object { if ($_.PingMs -ne $null) { $_.PingMs } else { [int]::MaxValue } })
            $Global:ProxyItems.Clear()
            foreach ($s in $sorted) { $Global:ProxyItems.Add($s) | Out-Null }
            Update-ProxyCount
            $ok = ($Global:ProxyItems | Where-Object { $_.Status -eq "✓ OK" }).Count
            Log "Тест завершён: $ok рабочих из $total"
        }
    })
    $pollTimer.Start()
})

(ctrl 'BtnPApply').Add_Click({
    $best = $Global:ProxyItems | Where-Object { $_.Status -eq "✓ OK" } | Select-Object -First 1
    if (-not $best) { [System.Windows.MessageBox]::Show("Нет рабочих прокси. Проведи тест.", "DiscordFix"); return }
    $addr = $best.Address
    $type = if ($best.Type -eq "SOCKS5") { "socks=5" } else { "http" }

    # Set Windows system proxy
    $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
    Set-ItemProperty $regPath -Name ProxyServer  -Value $addr
    Set-ItemProperty $regPath -Name ProxyEnable  -Value 1
    # Notify WinInet
    try {
        Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public class WinInet {
    [DllImport("wininet.dll", SetLastError=true)]
    public static extern bool InternetSetOption(IntPtr h, int o, IntPtr buf, int len);
    public static void Refresh() {
        InternetSetOption(IntPtr.Zero, 39, IntPtr.Zero, 0);
        InternetSetOption(IntPtr.Zero, 37, IntPtr.Zero, 0);
    }
}
"@
        [WinInet]::Refresh()
    } catch {}

    $TxtProxySt.Text = "прокси: $addr"
    Log "Применён прокси: $addr ($($best.Ping))"
    [System.Windows.MessageBox]::Show("Системный прокси установлен:`n$addr`nПинг: $($best.Ping)", "Готово")
})

(ctrl 'BtnPClear').Add_Click({
    $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
    Set-ItemProperty $regPath -Name ProxyEnable -Value 0
    try { [WinInet]::Refresh() } catch {}
    $TxtProxySt.Text = "прокси: не задан"
    Log "Прокси отключён"
})

# ─────────────────────────── Start & Show ──────────────────────────────────
$matTimer.Start()
$stTimer.Start()
Log "DiscordFix Neon Launcher запущен"

$W.ShowDialog() | Out-Null
$matTimer.Stop(); $stTimer.Stop()
