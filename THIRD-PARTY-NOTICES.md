# Third-party notices

| Component | Source and terms |
| --- | --- |
| Laravel | Composer obtains the official Laravel skeleton under the MIT license. Keep its upstream notice with the application and record its dependencies in the application's lockfiles. [Laravel skeleton](https://github.com/laravel/laravel) |
| WordPress and WP-CLI | Core comes from the official WordPress image and is GPL-2.0-or-later. WP-CLI is fetched by version and checksum and is MIT-licensed. [WordPress license](https://wordpress.org/about/license/) · [WP-CLI license](https://github.com/wp-cli/wp-cli/blob/main/LICENSE) |
| OpenCart | Obtain the stock release ZIP from upstream. OpenCart is GPL-3.0-or-later. Bundled dependencies and media can have their own terms. [OpenCart release](https://github.com/opencart/opencart/releases/tag/4.1.0.4) · [License](https://github.com/opencart/opencart/blob/4.1.0.4/LICENSE.md) |
| Container images | The profiles use upstream PHP, Composer, Node, Nginx, WordPress and MySQL images. Review component notices and source obligations when distributing an image. [Docker Official Images](https://github.com/docker-library/official-images) |

The Nginx/FPM layout, public front controller and selected extension decisions were evaluated in the historical DockerLaravel project, which has no declared license. Confirm provenance and rights with the repository owner before reusing substantial historical source. A repository-level license for the original infrastructure awaits the owner's choice.
