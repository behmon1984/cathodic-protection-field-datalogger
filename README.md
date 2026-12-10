# Cathodic protection field datalogger (2018-2019)

A handheld kit for the routine survey of cathodic protection (CP) systems: buried pipelines,
tanks, towers and other steel structures protected by impressed current or sacrificial anodes.

A small measuring board (Arduino Mega 2560 with a 16-bit AD7715 ADC and an ACS758 hall
current sensor) plugs into an Android phone over USB OTG. The Android app lists the points
to be measured, sorted by distance from the phone's GPS position. The technician picks a
point, the app walks through the readings that type of point needs, takes each value from
the board and stores it. At the end of the day the phone's database is exported as one
file and imported into the office maintenance system.

The project was built and field-tested but never sold.

## What it measures

Point types (from the app's lookup table):

| Code | Point type |
| --- | --- |
| 10 | Impressed-current CP station (rectifier) |
| 11 | Sacrificial-anode station |
| 20-24 | Test points: ground pit, marker post, riser, cased crossing, foreign-line crossing |
| 30 | Station insulation joint |
| 40 | Line insulation joint |
| 50 | Anode bed |

Readings: DC voltage (pipe-to-soil potential, on and off), AC voltage, frequency, DC current
and a pulse counter, each with the steps and help pictures the app shows for that
point type.

## Repository layout

| Path | Contents |
| --- | --- |
| `android/` | B4A (Basic4Android) project, last version (1398-07-28, Oct 2019). `Files/dlogger.db` is an empty demo database, login `admin` / `admin`. |
| `firmware/` | Arduino sketch for the measuring board: ADC reading, V/I calculation, calibration, frequency meter, standby. |
| `hardware/pcb/` | Altium Designer project of the measuring board (1398-01-24). |
| `hardware/enclosure/` | SolidWorks model of the handheld box (prepared for 3D printing). |
| `hardware/simulation/` | Multisim simulations of the op-amp divider and zero detector. |

## Building

- Android: open `android/dLogger.b4a` in B4A. Signing keys are not included; create your own.
- Firmware: Arduino IDE, board "Arduino Mega 2560". `RunningAverage` and `SimpleMap` are bundled.
- PCB: Altium Designer 18 or later.

## Licence

- Code (`android/`, `firmware/`): MIT, see [`LICENSE`](LICENSE).
- Hardware (`hardware/`): CC BY-SA 4.0.
- Documentation and images: CC BY 4.0.

Third-party code: `firmware/.../RunningAverage.*` by Rob Tillaart (public domain);
`firmware/.../SimpleMap.h` from [spacehuhn/SimpleMap](https://github.com/spacehuhn/SimpleMap)
(see upstream licence).
