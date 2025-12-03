#!/usr/bin/env python3

import gi
gi.require_version('Gtk', '3.0')
gi.require_version('AppIndicator3', '0.1')

from gi.repository import Gtk, AppIndicator3, GObject
import subprocess
import sys

class ThermalIndicator:
    def __init__(self):
        self.indicator = AppIndicator3.Indicator.new(
            "thermal-monitor",
            "temperature",
            AppIndicator3.IndicatorCategory.SYSTEM_SERVICES
        )
        self.indicator.set_status(AppIndicator3.IndicatorStatus.ACTIVE)
        
        # Menú
        self.menu = Gtk.Menu()
        
        # Item principal con temperatura y fan
        self.label_item = Gtk.MenuItem(label="88°C | 50%")
        self.label_item.connect("activate", self.on_label_click)
        self.menu.append(self.label_item)
        
        self.menu.append(Gtk.SeparatorMenuItem())
        
        # Abrir monitor completo
        open_item = Gtk.MenuItem(label="Abrir Monitor")
        open_item.connect("activate", self.open_monitor)
        self.menu.append(open_item)
        
        self.menu.append(Gtk.SeparatorMenuItem())
        
        # Salir
        exit_item = Gtk.MenuItem(label="Salir")
        exit_item.connect("activate", self.quit)
        self.menu.append(exit_item)
        
        self.menu.show_all()
        self.indicator.set_menu(self.menu)
        
        # Actualizar cada 2 segundos
        GObject.timeout_add_seconds(2, self.update_display)
        
    def get_temperature(self):
        """Obtener temperatura de CPU"""
        try:
            result = subprocess.run(
                ["sensors"],
                capture_output=True,
                text=True,
                timeout=2
            )
            for line in result.stdout.split('\n'):
                if "Package id 0" in line:
                    parts = line.split('+')
                    if len(parts) > 1:
                        temp = parts[1].split('°')[0]
                        return float(temp)
        except:
            pass
        
        try:
            with open('/sys/class/thermal/thermal_zone0/temp', 'r') as f:
                temp = int(f.read().strip()) / 1000
                return float(temp)
        except:
            return None
    
    def get_fan_speed(self):
        """Obtener velocidad del fan en RPM (Toshiba Z40)"""
        try:
            result = subprocess.run(
                ["sensors"],
                capture_output=True,
                text=True,
                timeout=2
            )
            for line in result.stdout.split('\n'):
                if line.startswith("fan1:"):
                    parts = line.split()
                    if len(parts) >= 2:
                        rpm = int(parts[1])
                        return rpm
        except:
            pass
        return None
    
    def get_fan_percentage(self):
        """Calcular porcentaje del fan (Toshiba Z40)"""
        rpm = self.get_fan_speed()
        if rpm is None:
            return None

        # Rango de RPM para Toshiba Z40
        min_rpm = 0
        max_rpm = 6000

        if rpm < min_rpm:
            percentage = 0
        elif rpm > max_rpm:
            percentage = 100
        else:
            percentage = (rpm / max_rpm) * 100

        return int(percentage)
    
    def update_display(self):
        """Actualizar indicador con solo números"""
        temp = self.get_temperature()
        fan_pct = self.get_fan_percentage()
        
        if temp is not None:
            temp_str = f"{temp:.0f}°C"
        else:
            temp_str = "--°C"
        
        if fan_pct is not None:
            fan_str = f"{fan_pct}%"
        else:
            fan_str = "--%"
        
        # Label simple: solo números
        label_text = f"{temp_str} | {fan_str}"
        self.label_item.set_label(label_text)
        
        return True
    
    def on_label_click(self, widget):
        """Click en números - mostrar popup con info"""
        temp = self.get_temperature()
        rpm = self.get_fan_speed()
        fan_pct = self.get_fan_percentage()
        
        if temp:
            msg = f"Temperatura: {temp:.1f}°C\nVelocidad Fan: {rpm} RPM ({fan_pct}%)"
            subprocess.run([
                "zenity", "--info",
                "--title=Monitor Térmico",
                "--text=" + msg
            ], capture_output=True)
    
    def open_monitor(self, widget):
        """Abrir monitor completo en terminal"""
        subprocess.Popen([
            "bash",
            "/home/juan/Escritorio/osiris/pc-hardware/system-tuning/monitor-thermal-83.sh"
        ])
    
    def quit(self, widget):
        """Salir"""
        Gtk.main_quit()

if __name__ == "__main__":
    indicator = ThermalIndicator()
    
    import signal
    signal.signal(signal.SIGINT, lambda *args: Gtk.main_quit())
    
    Gtk.main()

