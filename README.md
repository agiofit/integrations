# Agio Fit integrations

Ways to use [Agio Fit](https://agiofit.org/) with commercial platforms.

| Platform | What it does | Status |
|---|---|---|
| [Shopify](shopify/) | Shows the measurements of a garment on its product page, with a file to download. No app to install | Tested on one temporary store |

## Why a separate repository

The [Agio Fit data model](https://github.com/agiofit/agiofit) does not depend on any vendor.
Integrations with a vendor's product do, so they are kept here. Nothing in this repository is part
of the specification, and no shop has to use it to publish a Cut Profile.

## What every integration here respects

- **Garments only.** It publishes the measurements of a garment. It never asks shoppers for their
  own.
- **No size worked out by the shop.** The comparison with a Fit Profile happens where the person
  keeps it. The shop does not see the profile, and neither does this project.
- **Nothing sent elsewhere.** No server of ours, no tracking, no request to another site.
- **Names from the published schema.** Measurement names are checked against it on every change.

## Checks

```sh
pip install jsonschema
python check.py

gem install liquid -v 5.14.1
ruby shopify/render_test.rb
```

`check.py` downloads the published schema from agiofit.org. The second test renders the recipe with
the template engine that Shopify publishes. Neither needs a Shopify account.

## Contributing

Sign off your commits (`git commit -s`). Contributions are accepted under the licence below, with
no CLA. Do not send measurements of real people, yours included: the examples are invented and must
stay that way.

## Licence

Apache 2.0, see `LICENSE`. Agio Fit is not affiliated with the platforms named here, and their
names belong to their owners.
