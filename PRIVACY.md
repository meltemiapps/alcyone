# Privacy

Alcyone collects no data.

- No tracking, no analytics, no advertising, no accounts and no third-party code.
- Your place, alarms, notes and language are stored in the app's own folder on your device. Your device backup may include them.
- **Location** is optional. The app reads it once, when you tap "Use my location", and rounds it to about a kilometre. You can pick a place from the list instead.
- **Weather forecast** is off until you turn it on. Then your device asks the Norwegian Meteorological Institute (`api.met.no`) directly. It sends the rounded position of the chosen place and the app's name. MET Norway also sees your IP address, as any website does. Turning the forecast off deletes the downloaded forecast.
- **Notifications** are planned on your device. There is no push server.
- If you have an Apple Watch, the iPhone and the watch exchange your settings directly through Apple's WatchConnectivity.
- Deleting the app deletes its data.

The privacy manifest (`Shared/Resources/PrivacyInfo.xcprivacy`) declares no tracking and no collected data types. The app can check its own bundle for tracking code under Settings, Privacy.
