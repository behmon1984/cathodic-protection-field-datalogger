# Cathodic protection field datalogger (2018-2019)

A handheld kit for the routine survey of cathodic protection (CP) systems: buried pipelines,
tanks, towers and other steel structures protected by impressed current or sacrificial anodes.

<p align="center"><img src="media/enclosure-render.jpg" width="520" alt="Handheld enclosure, SolidWorks render"></p>

In a CP survey a technician visits every rectifier station, test post, insulation joint and
anode bed on the network and writes down a few voltages and currents at each. On paper this
is slow, readings get copied wrongly, and nobody can prove the technician was actually at
the point. This kit replaces the notebook:

1. A small measuring board reads the probes: DC and AC voltage, frequency and DC current.
2. The board plugs into an ordinary Android phone over USB OTG. The phone provides the
   screen, the GPS and the storage.
3. The app lists the points to be measured, sorted by distance from the phone's position,
   so the nearest point is on top. The technician picks it, and the app walks through the
   readings that type of point needs, with a picture for each step.
4. Each reading is stored with the time and the GPS position where it was taken.
5. At the end of the day the phone's database is exported as one file and imported into
   the office maintenance system.

The project was built and field-tested but never sold.

## How it works

```
 probes ──► measuring board ──USB OTG (serial 9600 8N1)──► Android app ──► SQLite ──► export file
            Arduino Mega 2560                               GPS, point list,
            AD7715 16-bit ADCs                              guided steps
            ACS758 hall current sensor
```

### Measuring board

- **Arduino Mega 2560** with **AD7715** 16-bit sigma-delta ADCs on SPI and an
  **LM385-2.5** voltage reference.
- **ACS758** hall-effect sensor for DC current.
- Two input jacks with detect pins. Plugging a probe into the voltage or current jack
  switches the board into that mode. The board then runs the ADC self-calibration, picks
  the gain, and sends a reading every 2 s. With no probe plugged in it goes to standby.
- Frequency is measured from zero crossings of the sampled AC signal, and a running average
  smooths the readings.

Serial messages to the phone are plain text lines, for example `V:<Vdc>;<Vac>;<f>` in voltage
mode and `C:<I>;<f>` in current mode, plus `Vc`/`Vd`/`Ic`/`Id` when a probe is connected or
disconnected.

[`hardware/pcb/adc-front-end-2018.pdf`](hardware/pcb/adc-front-end-2018.pdf) is an early
(October 2018) print of the ADC front end, with three AD7715 channels for DC voltage, AC
voltage and current:

<p align="center"><img src="media/adc-front-end-2018.png" width="760" alt="ADC front end schematic, October 2018"></p>

The final board (`hardware/pcb/`, Altium, 1398-01-24 = April 2019) puts the front end on
one board on top of the Arduino Mega.

### Android app

Written in B4A (Basic4Android). It reads the board through the `felUsbSerial` library at
9600 baud.

- **Point list and search:** points are grouped by domain (area) and type, can be searched,
  and are sorted by GPS distance. A point's stored position can be updated on site.
- **Guided measurement:** each point type has its own screen (CP station, test point, line
  insulation joint, station insulation joint, anode bed) with the expected steps and help
  pictures. Values come from the board, or can be typed in by hand when the board is not
  connected.
- **History cards:** past voltage, current and counter values of a point.
- **Users:** an admin and a technician role. The admin imports the point list for a crew
  and exports the collected database (`Download/dlogger-backup.db`).

Point types (from the app's lookup table):

| Code | Point type |
| --- | --- |
| 10 | Impressed-current CP station (rectifier) |
| 11 | Sacrificial-anode station |
| 20-24 | Test points: ground pit, marker post, riser, cased crossing, foreign-line crossing |
| 30 | Station insulation joint |
| 40 | Line insulation joint |
| 50 | Anode bed |

### Enclosure

A two-part handheld box designed in SolidWorks and 3D printed, with the measuring board
inside and a window in the top frame (`hardware/enclosure/`).

## Repository layout

| Path | Contents |
| --- | --- |
| `android/` | B4A project, last version (1398-07-28, Oct 2019). `Files/dlogger.db` is an empty demo database, login `admin` / `admin`. |
| `firmware/` | Arduino sketch for the measuring board: ADC set-up and calibration, V/I calculation, frequency meter, standby. |
| `hardware/pcb/` | Altium Designer project of the measuring board, and the 2018 ADC front-end print. |
| `hardware/enclosure/` | SolidWorks parts, assembly and renders of the handheld box. |
| `hardware/simulation/` | Multisim simulations of the op-amp divider and zero-crossing detector. |
| `media/` | Images used in this README. |

## Building

- Android: open `android/dLogger.b4a` in B4A. Signing keys are not included; create your own.
- Firmware: Arduino IDE, board "Arduino Mega 2560". `RunningAverage` and `SimpleMap` are bundled.
- PCB: Altium Designer 18 or later.

## Related

[Cathodic protection remote monitoring](https://github.com/behmon1984/cathodic-protection-remote-monitoring)
is the fixed counterpart: a unit that stays in the rectifier cabinet and reports over a
cellular link.

## Licence

- Code (`android/`, `firmware/`): MIT, see [`LICENSE`](LICENSE).
- Hardware (`hardware/`): CC BY-SA 4.0.
- Documentation and images: CC BY 4.0.

Third-party code: `firmware/.../RunningAverage.*` by Rob Tillaart (public domain);
`firmware/.../SimpleMap.h` from [spacehuhn/SimpleMap](https://github.com/spacehuhn/SimpleMap)
(see upstream licence).
