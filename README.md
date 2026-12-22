# gittuf.dev

The website and documentation for gittuf. See:
[https://gittuf.dev/](https://gittuf.dev/).

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](/CONTRIBUTING.md).

## Building and previewing changes to the site locally

Assuming [Jekyll] and [Bundler] are installed on your computer:

1.  Change your working directory to the root directory of your site.

2.  Run `bundle install`.

3.  Run `bundle exec jekyll serve` to build your site and preview it at
    `localhost:4000`.

    The built site is stored in the directory `_site`.

### Using Docker

If you prefer not to install Ruby and Bundler locally, you can build and
preview the site using [Docker]:

1.  Build the image:

    ```sh
    docker build -t gittuf-site .
    ```

2.  Start the Jekyll server with live reload:

    ```sh
    docker run --rm -p 4000:4000 -p 35729:35729 -v "$(pwd):/site" gittuf-site
    ```

    Once running, preview the site at [http://localhost:4000](http://localhost:4000).

[Jekyll]: https://jekyllrb.com/
[Bundler]: https://bundler.io/
[Docker]: https://www.docker.com/
